import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../../../election_config/domain/entities/custom_column.dart';
import '../../../election_config/domain/entities/vote_option.dart';
import '../../../election_config/domain/use_cases/get_election_config.dart';
import '../../domain/entities/voter.dart';
import '../../domain/use_cases/add_to_charge.dart';
import '../../domain/use_cases/get_voters.dart';
import '../../domain/use_cases/remove_from_charge.dart';
import '../../domain/use_cases/set_vote_option.dart';
import '../../domain/use_cases/update_voter_field.dart';

part 'voters_event.dart';
part 'voters_state.dart';

@injectable
class VotersBloc extends Bloc<VotersEvent, VotersState> {
  final GetVoters _getVoters;
  final GetElectionConfig _getElectionConfig;
  final SetVoteOption _setVoteOption;
  final AddToCharge _addToCharge;
  final RemoveFromCharge _removeFromCharge;
  final UpdateVoterField _updateVoterField;

  final String _electionId;
  final Viewer _viewer;

  StreamSubscription<List<Voter>>? _votersSub;
  StreamSubscription<ElectionConfig>? _configSub;

  List<Voter> _voters = const [];
  ElectionConfig? _config;

  /// The roll and the configuration arrive on separate streams. An empty list is
  /// a legitimate value — an election with no roll imported yet — so emptiness
  /// cannot stand in for "not loaded", and this flag has to.
  bool _votersArrived = false;
  VotersFilter _filter = const VotersFilter();

  /// Set when a mark also took charge of the voter. Consumed by the next
  /// _emitLoaded, which is the rebuild triggered by that same write.
  String? _pendingToast;

  VotersBloc({
    required GetVoters getVoters,
    required GetElectionConfig getElectionConfig,
    required SetVoteOption setVoteOption,
    required AddToCharge addToCharge,
    required RemoveFromCharge removeFromCharge,
    required UpdateVoterField updateVoterField,
    @factoryParam required String electionId,
    @factoryParam required Viewer viewer,
  })  : _getVoters = getVoters,
        _getElectionConfig = getElectionConfig,
        _setVoteOption = setVoteOption,
        _addToCharge = addToCharge,
        _removeFromCharge = removeFromCharge,
        _updateVoterField = updateVoterField,
        _electionId = electionId,
        _viewer = viewer,
        super(const VotersLoading()) {
    on<LoadVoters>(_onLoad);
    on<_VotersUpdated>(_onVotersUpdated);
    on<_ConfigUpdated>(_onConfigUpdated);
    on<_LoadFailed>((_, emit) => emit(const VotersError(ErrorMessages.server)));
    on<SetVoterOption>(_onSetVoteOption);
    on<AddSelfToCharge>(_onAddSelfToCharge);
    on<AssignMemberToVoter>(_onAssignMember);
    on<UnassignMemberFromVoter>(_onUnassignMember);
    on<EditVoterField>(_onEditField);
    on<FilterChanged>(_onFilterChanged);
    on<ClearFilters>(_onClearFilters);
    on<ToastDismissed>(_onToastDismissed);
  }

  @override
  Future<void> close() async {
    await _votersSub?.cancel();
    await _configSub?.cancel();
    return super.close();
  }

  void _onLoad(LoadVoters event, Emitter<VotersState> emit) {
    _votersArrived = false;
    _configSub?.cancel();
    _configSub = _getElectionConfig.execute(_electionId).listen(
          (config) => add(_ConfigUpdated(config)),
          onError: (_) => add(const _LoadFailed()),
        );

    _votersSub?.cancel();
    _votersSub =
        _getVoters.execute(electionId: _electionId, viewer: _viewer).listen(
              (voters) => add(_VotersUpdated(voters)),
              onError: (_) => add(const _LoadFailed()),
            );
  }

  void _onVotersUpdated(_VotersUpdated event, Emitter<VotersState> emit) {
    _voters = event.voters;
    _votersArrived = true;
    _emitLoaded(emit);
  }

  void _onConfigUpdated(_ConfigUpdated event, Emitter<VotersState> emit) {
    _config = event.config;
    _emitLoaded(emit);
  }

  /// The table cannot render before both streams have delivered: its columns are
  /// built from the election's configuration, and emitting with the roll still
  /// missing would flash the "no roll imported" state over real data.
  void _emitLoaded(Emitter<VotersState> emit) {
    final config = _config;
    if (config == null || !_votersArrived) return;

    final toast = _pendingToast;
    _pendingToast = null;

    emit(VotersLoaded(
      allVoters: _voters,
      visibleVoters: _applyFilter(_voters),
      voteOptions: config.voteOptions,
      customColumns: config.customColumns,
      filter: _filter,
      viewer: _viewer,
      counts: _countByOption(_voters),
      unmarkedCount: _voters.where((v) => v.voteOptionId == null).length,
      toastMessage: toast,
    ));
  }

  List<Voter> _applyFilter(List<Voter> voters) {
    final search = _filter.search.toLowerCase().trim();
    return voters.where((voter) {
      if (_filter.career != null && voter.career != _filter.career) return false;
      if (_filter.campus != null && voter.campus != _filter.campus) return false;
      if (_filter.voteOptionId != null &&
          voter.voteOptionId != _filter.voteOptionId) {
        return false;
      }
      if (search.isEmpty) return true;
      return voter.fullName.toLowerCase().contains(search) ||
          voter.nationalId.contains(search);
    }).toList();
  }

  Map<String, int> _countByOption(List<Voter> voters) {
    final counts = <String, int>{};
    for (final voter in voters) {
      final id = voter.voteOptionId;
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
    }
    return counts;
  }

  Future<void> _onSetVoteOption(
    SetVoterOption event,
    Emitter<VotersState> emit,
  ) async {
    final voter = _voters.firstWhere((v) => v.id == event.voterId);
    final wasInCharge = voter.isHandledBy(_viewer.uid);

    final result = await _setVoteOption.execute(
      electionId: _electionId,
      voterId: event.voterId,
      voteOptionId: event.voteOptionId,
      actor: _viewer,
    );

    result.fold(
      (failure) => emit(VotersError(failure.message)),
      (_) {
        // Marking takes charge. Only say so the first time it happens for
        // this voter — repeating it every mark would be noise.
        final tookCharge = event.voteOptionId != null && !wasInCharge;
        if (tookCharge) {
          _pendingToast = VoterStrings.tookCharge(voter.fullName);
        }
      },
    );
  }

  Future<void> _onAddSelfToCharge(
    AddSelfToCharge event,
    Emitter<VotersState> emit,
  ) async {
    final result = await _addToCharge.execute(
      electionId: _electionId,
      voterId: event.voterId,
      memberId: _viewer.uid,
      memberName: _viewer.displayName,
      actor: _viewer,
    );
    result.fold((failure) => emit(VotersError(failure.message)), (_) {});
  }

  Future<void> _onAssignMember(
    AssignMemberToVoter event,
    Emitter<VotersState> emit,
  ) async {
    final result = await _addToCharge.execute(
      electionId: _electionId,
      voterId: event.voterId,
      memberId: event.memberId,
      memberName: event.memberName,
      actor: _viewer,
    );
    result.fold((failure) => emit(VotersError(failure.message)), (_) {});
  }

  Future<void> _onUnassignMember(
    UnassignMemberFromVoter event,
    Emitter<VotersState> emit,
  ) async {
    final result = await _removeFromCharge.execute(
      electionId: _electionId,
      voterId: event.voterId,
      memberId: event.memberId,
      memberName: event.memberName,
      actor: _viewer,
    );
    result.fold((failure) => emit(VotersError(failure.message)), (_) {});
  }

  Future<void> _onEditField(
    EditVoterField event,
    Emitter<VotersState> emit,
  ) async {
    final result = await _updateVoterField.execute(
      electionId: _electionId,
      voterId: event.voterId,
      fieldKey: event.fieldKey,
      value: event.value,
      actor: _viewer,
    );
    result.fold((failure) => emit(VotersError(failure.message)), (_) {});
  }

  void _onFilterChanged(FilterChanged event, Emitter<VotersState> emit) {
    _filter = event.filter;
    _emitLoaded(emit);
  }

  void _onClearFilters(ClearFilters event, Emitter<VotersState> emit) {
    _filter = const VotersFilter();
    _emitLoaded(emit);
  }

  void _onToastDismissed(ToastDismissed event, Emitter<VotersState> emit) {
    final current = state;
    if (current is VotersLoaded) emit(current.copyWith(clearToast: true));
  }
}

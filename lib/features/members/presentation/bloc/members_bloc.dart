import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/constants/role_constants.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../../../voters/domain/entities/voter.dart';
import '../../../voters/domain/use_cases/get_voters.dart';
import '../../domain/entities/member.dart';
import '../../domain/use_cases/get_members.dart';
import '../../domain/use_cases/grant_role.dart';
import '../../domain/use_cases/set_counts_permission.dart';
import '../../domain/use_cases/set_member_sectors.dart';

part 'members_event.dart';
part 'members_state.dart';

@injectable
class MembersBloc extends Bloc<MembersEvent, MembersState> {
  final GetMembers _getMembers;
  final GrantRole _grantRole;
  final SetMemberSectors _setSectors;
  final SetCountsPermission _setCountsPermission;
  final GetVoters _getVoters;

  final String _electionId;
  final Viewer _viewer;

  StreamSubscription<List<Member>>? _membersSub;
  StreamSubscription<List<Voter>>? _votersSub;

  List<Member> _members = const [];
  Map<String, List<String>> _categoryValues = const {};

  MembersBloc({
    required GetMembers getMembers,
    required GrantRole grantRole,
    required SetMemberSectors setSectors,
    required SetCountsPermission setCountsPermission,
    required GetVoters getVoters,
    @factoryParam required String electionId,
    @factoryParam required Viewer viewer,
  })  : _getMembers = getMembers,
        _grantRole = grantRole,
        _setSectors = setSectors,
        _setCountsPermission = setCountsPermission,
        _getVoters = getVoters,
        _electionId = electionId,
        _viewer = viewer,
        super(const MembersLoading()) {
    on<LoadMembers>(_onLoad);
    on<_MembersUpdated>(_onMembersUpdated);
    on<_MembersFailed>(
        (_, emit) => emit(const MembersFailure(ErrorMessages.server)));
    on<GrantMemberRole>(_onGrantRole);
    on<UpdateMemberSectors>(_onSetSectors);
    on<ToggleCountsPermission>(_onToggleCounts);
    on<MemberErrorDismissed>(_onErrorDismissed);
  }

  @override
  Future<void> close() async {
    await _membersSub?.cancel();
    await _votersSub?.cancel();
    return super.close();
  }

  void _onLoad(LoadMembers event, Emitter<MembersState> emit) {
    _membersSub?.cancel();
    _membersSub = _getMembers.execute(_electionId).listen(
          (members) => add(_MembersUpdated(members)),
          onError: (_) => add(const _MembersFailed()),
        );

    // The sector picker offers only values that exist in the roll: a sector
    // built from a value nobody carries silently grants access to nobody.
    _votersSub?.cancel();
    _votersSub =
        _getVoters.execute(electionId: _electionId, viewer: _viewer).listen(
      (voters) {
        _categoryValues = {
          FirestoreFields.career:
              voters.map((v) => v.career).toSet().toList()..sort(),
          FirestoreFields.campus:
              voters.map((v) => v.campus).toSet().toList()..sort(),
        };
        if (_members.isNotEmpty) add(_MembersUpdated(_members));
      },
      onError: (_) {},
    );
  }

  void _onMembersUpdated(_MembersUpdated event, Emitter<MembersState> emit) {
    _members = event.members;
    emit(MembersLoaded(
      members: _members,
      viewer: _viewer,
      categoryValues: _categoryValues,
    ));
  }

  Future<void> _onGrantRole(
    GrantMemberRole event,
    Emitter<MembersState> emit,
  ) async {
    final result = await _grantRole.execute(
      electionId: _electionId,
      uid: event.uid,
      currentRole: event.currentRole,
      role: event.role,
      actor: _viewer,
    );
    _reportIfFailed(result.fold((failure) => failure.message, (_) => null), emit);
  }

  Future<void> _onSetSectors(
    UpdateMemberSectors event,
    Emitter<MembersState> emit,
  ) async {
    final result = await _setSectors.execute(
      electionId: _electionId,
      uid: event.uid,
      sectors: event.sectors,
      actor: _viewer,
    );
    _reportIfFailed(result.fold((failure) => failure.message, (_) => null), emit);
  }

  Future<void> _onToggleCounts(
    ToggleCountsPermission event,
    Emitter<MembersState> emit,
  ) async {
    final result = await _setCountsPermission.execute(
      electionId: _electionId,
      uid: event.uid,
      canViewCounts: event.canViewCounts,
      actor: _viewer,
    );
    _reportIfFailed(result.fold((failure) => failure.message, (_) => null), emit);
  }

  void _reportIfFailed(String? message, Emitter<MembersState> emit) {
    if (message == null) return;
    final current = state;
    if (current is MembersLoaded) {
      emit(current.copyWith(errorMessage: message));
    }
  }

  void _onErrorDismissed(
    MemberErrorDismissed event,
    Emitter<MembersState> emit,
  ) {
    final current = state;
    if (current is MembersLoaded) emit(current.copyWith(clearError: true));
  }
}

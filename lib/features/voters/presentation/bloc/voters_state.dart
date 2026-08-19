part of 'voters_bloc.dart';

sealed class VotersState extends Equatable {
  const VotersState();
  @override
  List<Object?> get props => [];
}

final class VotersLoading extends VotersState {
  const VotersLoading();
}

final class VotersError extends VotersState {
  final String message;
  const VotersError(this.message);
  @override
  List<Object?> get props => [message];
}

final class VotersLoaded extends VotersState {
  /// Everything inside the viewer's access ceiling, before the filter.
  final List<Voter> allVoters;

  /// What the filter leaves visible. This is what the table renders.
  final List<Voter> visibleVoters;

  final List<VoteOption> voteOptions;
  final List<CustomColumn> customColumns;
  final VotersFilter filter;
  final Viewer viewer;

  /// Per-option counts over the whole ceiling, not over the filtered view: the
  /// number answers "how is the election going", not "what am I looking at".
  final Map<String, int> counts;
  final int unmarkedCount;

  final String? toastMessage;

  const VotersLoaded({
    required this.allVoters,
    required this.visibleVoters,
    required this.voteOptions,
    required this.customColumns,
    required this.filter,
    required this.viewer,
    required this.counts,
    required this.unmarkedCount,
    this.toastMessage,
  });

  bool get _hasNothing => allVoters.isEmpty && !filter.isActive;

  /// Nothing has been imported yet. Only a viewer who sees the whole roll can
  /// tell this apart from a badly configured sector.
  bool get rollIsEmpty => _hasNothing && viewer.seesWholeRoll;

  /// The roll exists but the viewer's sectors match nobody — usually a sector
  /// configured with a value no voter carries.
  bool get sectorIsEmpty => _hasNothing && !viewer.seesWholeRoll;

  /// There is data, the filter just excludes all of it.
  bool get filteredToNothing => visibleVoters.isEmpty && allVoters.isNotEmpty;

  bool get showsCounts => viewer.seesCounts;

  VotersLoaded copyWith({
    List<Voter>? allVoters,
    List<Voter>? visibleVoters,
    List<VoteOption>? voteOptions,
    List<CustomColumn>? customColumns,
    VotersFilter? filter,
    Viewer? viewer,
    Map<String, int>? counts,
    int? unmarkedCount,
    String? toastMessage,
    bool clearToast = false,
  }) {
    return VotersLoaded(
      allVoters: allVoters ?? this.allVoters,
      visibleVoters: visibleVoters ?? this.visibleVoters,
      voteOptions: voteOptions ?? this.voteOptions,
      customColumns: customColumns ?? this.customColumns,
      filter: filter ?? this.filter,
      viewer: viewer ?? this.viewer,
      counts: counts ?? this.counts,
      unmarkedCount: unmarkedCount ?? this.unmarkedCount,
      toastMessage: clearToast ? null : (toastMessage ?? this.toastMessage),
    );
  }

  @override
  List<Object?> get props => [
        allVoters,
        visibleVoters,
        voteOptions,
        customColumns,
        filter,
        viewer,
        counts,
        unmarkedCount,
        toastMessage,
      ];
}

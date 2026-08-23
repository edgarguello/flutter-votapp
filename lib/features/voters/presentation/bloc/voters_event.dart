part of 'voters_bloc.dart';

sealed class VotersEvent extends Equatable {
  const VotersEvent();
  @override
  List<Object?> get props => [];
}

final class LoadVoters extends VotersEvent {
  const LoadVoters();
}

final class _VotersUpdated extends VotersEvent {
  final List<Voter> voters;
  const _VotersUpdated(this.voters);
  @override
  List<Object?> get props => [voters];
}

final class _ConfigUpdated extends VotersEvent {
  final ElectionConfig config;
  const _ConfigUpdated(this.config);
  @override
  List<Object?> get props => [config.voteOptions, config.customColumns];
}

final class _LoadFailed extends VotersEvent {
  const _LoadFailed();
}

/// Setting an option also takes charge of the voter, in one write.
final class SetVoterOption extends VotersEvent {
  final String voterId;
  final String? voteOptionId;
  const SetVoterOption({required this.voterId, required this.voteOptionId});
  @override
  List<Object?> get props => [voterId, voteOptionId];
}

final class AddSelfToCharge extends VotersEvent {
  final String voterId;
  const AddSelfToCharge(this.voterId);
  @override
  List<Object?> get props => [voterId];
}

/// A coordinator putting somebody else in charge of a voter.
final class AssignMemberToVoter extends VotersEvent {
  final String voterId;
  final String memberId;
  final String memberName;
  const AssignMemberToVoter({
    required this.voterId,
    required this.memberId,
    required this.memberName,
  });
  @override
  List<Object?> get props => [voterId, memberId, memberName];
}

final class UnassignMemberFromVoter extends VotersEvent {
  final String voterId;
  final String memberId;
  final String memberName;
  const UnassignMemberFromVoter({
    required this.voterId,
    required this.memberId,
    required this.memberName,
  });
  @override
  List<Object?> get props => [voterId, memberId, memberName];
}

final class EditVoterField extends VotersEvent {
  final String voterId;
  final String fieldKey;
  final String value;
  const EditVoterField({
    required this.voterId,
    required this.fieldKey,
    required this.value,
  });
  @override
  List<Object?> get props => [voterId, fieldKey, value];
}

final class FilterChanged extends VotersEvent {
  final VotersFilter filter;
  const FilterChanged(this.filter);
  @override
  List<Object?> get props => [filter];
}

final class ClearFilters extends VotersEvent {
  const ClearFilters();
}

final class ToastDismissed extends VotersEvent {
  const ToastDismissed();
}

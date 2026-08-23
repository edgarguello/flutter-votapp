part of 'members_bloc.dart';

sealed class MembersEvent extends Equatable {
  const MembersEvent();
  @override
  List<Object?> get props => [];
}

final class LoadMembers extends MembersEvent {
  const LoadMembers();
}

final class _MembersUpdated extends MembersEvent {
  final List<Member> members;
  const _MembersUpdated(this.members);
  @override
  List<Object?> get props => [members];
}

final class _MembersFailed extends MembersEvent {
  const _MembersFailed();
}

final class GrantMemberRole extends MembersEvent {
  final String uid;
  final Role currentRole;
  final Role role;
  const GrantMemberRole({
    required this.uid,
    required this.currentRole,
    required this.role,
  });
  @override
  List<Object?> get props => [uid, currentRole, role];
}

final class UpdateMemberSectors extends MembersEvent {
  final String uid;
  final List<Map<String, String>> sectors;
  const UpdateMemberSectors({required this.uid, required this.sectors});
  @override
  List<Object?> get props => [uid, sectors];
}

final class ToggleCountsPermission extends MembersEvent {
  final String uid;
  final bool canViewCounts;
  const ToggleCountsPermission({required this.uid, required this.canViewCounts});
  @override
  List<Object?> get props => [uid, canViewCounts];
}

final class MemberErrorDismissed extends MembersEvent {
  const MemberErrorDismissed();
}

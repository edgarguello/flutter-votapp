import 'package:equatable/equatable.dart';

import '../../../../core/constants/role_constants.dart';

/// Who is looking at the app right now, inside one election. Every permission
/// decision in the UI and in the use cases reads from here — never from the
/// widget tree, and never from Firebase Auth directly.
class Viewer extends Equatable {
  final String uid;
  final String displayName;
  final Role role;
  final bool isSuperUser;

  /// Access ceiling: the sectors this viewer may query. Each entry is a map of
  /// categoryId -> value, ANDed inside, ORed across. Empty means no restriction
  /// for coordinators and above, and no access for punters.
  final List<Map<String, String>> sectors;

  /// Punters do not see the per-option counts unless a coordinator grants it.
  final bool canViewCounts;

  const Viewer({
    required this.uid,
    required this.displayName,
    required this.role,
    required this.sectors,
    this.canViewCounts = false,
    this.isSuperUser = false,
  });

  bool get seesWholeRoll => isSuperUser || role.satisfies(Role.coordinator);

  bool get seesCounts => seesWholeRoll || canViewCounts;

  /// Punters may add only themselves to "a cargo de"; coordinators may name anyone.
  bool get canAssignAnyone => seesWholeRoll;

  bool get canEditPhone => seesWholeRoll;

  /// OBS is the free-text notes column, editable by punters too.
  bool get canEditObs => isSuperUser || role.satisfies(Role.punter);

  bool get canEditElectionColumns => seesWholeRoll;

  /// Coordinators and admins reach the members screen; the superUser always does.
  bool get canManageMembers => isSuperUser || role.canManageMembers;

  /// Which roles this viewer may hand out. Drives the role picker, and is
  /// checked again in the use case.
  List<Role> get grantableRoles =>
      isSuperUser ? Role.values : role.grantableRoles;

  /// Whether this viewer may touch a member who currently holds [currentRole].
  /// The superUser is above everyone, so only their own row is off limits.
  bool canModifyMemberWith(Role currentRole) =>
      isSuperUser || role.canModify(currentRole);

  bool get canSetVoteOption => isSuperUser || role.satisfies(Role.punter);

  @override
  List<Object?> get props =>
      [uid, displayName, role, isSuperUser, sectors, canViewCounts];
}

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/role_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../repositories/members_repository.dart';

@injectable
class GrantRole {
  final MembersRepository _repository;
  const GrantRole(this._repository);

  /// Nobody may grant their own level or above, and nobody may act on somebody
  /// at or above their own level. A coordinator therefore only ever creates
  /// punters, and cannot touch a coordinator or an admin at all.
  ///
  /// The check lives here and not in the role picker: hiding an option is a
  /// convenience for the user, this is the rule.
  Future<Either<Failure, void>> execute({
    required String electionId,
    required String uid,
    required Role currentRole,
    required Role role,
    required Viewer actor,
  }) async {
    if (uid == actor.uid) {
      return const Left(PermissionFailure(MemberStrings.cannotChangeOwnRole));
    }
    // Both ends of the change are checked. Who you may act on is a separate
    // question from what you may hand out: a coordinator can grant punter, but
    // not to somebody who is currently an admin.
    if (!actor.canModifyMemberWith(currentRole)) {
      return const Left(PermissionFailure(MemberStrings.cannotModifyMember));
    }
    if (!actor.isSuperUser && !actor.role.canGrant(role)) {
      return const Left(PermissionFailure(MemberStrings.cannotGrantRole));
    }
    return _repository.setRole(electionId: electionId, uid: uid, role: role);
  }
}

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../repositories/members_repository.dart';

@injectable
class SetCountsPermission {
  final MembersRepository _repository;
  const SetCountsPermission(this._repository);

  Future<Either<Failure, void>> execute({
    required String electionId,
    required String uid,
    required bool canViewCounts,
    required Viewer actor,
  }) async {
    if (!actor.canManageMembers) {
      return const Left(PermissionFailure(MemberStrings.cannotManageMembers));
    }
    return _repository.setCanViewCounts(
      electionId: electionId,
      uid: uid,
      canViewCounts: canViewCounts,
    );
  }
}

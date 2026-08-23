import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../repositories/voters_repository.dart';

@injectable
class RemoveFromCharge {
  final VotersRepository _repository;
  const RemoveFromCharge(this._repository);

  /// A punter may take themselves off a voter; only a coordinator may take
  /// somebody else off. Same asymmetry as adding.
  Future<Either<Failure, void>> execute({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  }) async {
    final isSelf = memberId == actor.uid;
    if (!isSelf && !actor.canAssignAnyone) {
      return const Left(PermissionFailure(MemberStrings.cannotAssignOthers));
    }
    return _repository.removeFromCharge(
      electionId: electionId,
      voterId: voterId,
      memberId: memberId,
      memberName: memberName,
      actor: actor,
    );
  }
}

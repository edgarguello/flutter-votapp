import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../repositories/voters_repository.dart';

@injectable
class AddToCharge {
  final VotersRepository _repository;
  const AddToCharge(this._repository);

  /// A punter may add only themselves. The guard lives here, not in the widget:
  /// hiding the button is convenience, this is the rule.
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
    return _repository.addToCharge(
      electionId: electionId,
      voterId: voterId,
      memberId: memberId,
      memberName: memberName,
      actor: actor,
    );
  }
}

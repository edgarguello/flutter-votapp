import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../repositories/voters_repository.dart';

@injectable
class SetVoteOption {
  final VotersRepository _repository;
  const SetVoteOption(this._repository);

  Future<Either<Failure, void>> execute({
    required String electionId,
    required String voterId,
    required String? voteOptionId,
    required Viewer actor,
  }) async {
    if (!actor.canSetVoteOption) {
      return const Left(PermissionFailure(ErrorMessages.permission));
    }
    return _repository.setVoteOption(
      electionId: electionId,
      voterId: voterId,
      voteOptionId: voteOptionId,
      actor: actor,
    );
  }
}

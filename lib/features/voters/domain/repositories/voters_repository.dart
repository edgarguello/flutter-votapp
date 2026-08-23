import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../entities/voter.dart';

abstract class VotersRepository {
  /// Real-time roll, already constrained to what the viewer may access.
  Stream<List<Voter>> watchVoters({
    required String electionId,
    required Viewer viewer,
  });

  /// Setting an option and taking charge is one write: the actor's uid joins
  /// assignedToIds in the same operation. Passing a null option clears the mark.
  Future<Either<Failure, void>> setVoteOption({
    required String electionId,
    required String voterId,
    required String? voteOptionId,
    required Viewer actor,
  });

  Future<Either<Failure, void>> addToCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  });

  Future<Either<Failure, void>> removeFromCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  });

  Future<Either<Failure, void>> updateField({
    required String electionId,
    required String voterId,
    required String fieldKey,
    required String value,
    required Viewer actor,
  });
}

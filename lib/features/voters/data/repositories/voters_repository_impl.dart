import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../../domain/entities/voter.dart';
import '../../domain/repositories/voters_repository.dart';
import '../sources/voters_source.dart';

@LazySingleton(as: VotersRepository)
class VotersRepositoryImpl implements VotersRepository {
  final VotersSource _source;
  const VotersRepositoryImpl(this._source);

  @override
  Stream<List<Voter>> watchVoters({
    required String electionId,
    required Viewer viewer,
  }) =>
      _source.watch(electionId: electionId, viewer: viewer);

  @override
  Future<Either<Failure, void>> setVoteOption({
    required String electionId,
    required String voterId,
    required String? voteOptionId,
    required Viewer actor,
  }) =>
      _guard(() => _source.setVoteOption(
            electionId: electionId,
            voterId: voterId,
            voteOptionId: voteOptionId,
            actor: actor,
          ));

  @override
  Future<Either<Failure, void>> addToCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  }) =>
      _guard(() => _source.addToCharge(
            electionId: electionId,
            voterId: voterId,
            memberId: memberId,
            memberName: memberName,
            actor: actor,
          ));

  @override
  Future<Either<Failure, void>> removeFromCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  }) =>
      _guard(() => _source.removeFromCharge(
            electionId: electionId,
            voterId: voterId,
            memberId: memberId,
            memberName: memberName,
            actor: actor,
          ));

  @override
  Future<Either<Failure, void>> updateField({
    required String electionId,
    required String voterId,
    required String fieldKey,
    required String value,
    required Viewer actor,
  }) =>
      _guard(() => _source.updateField(
            electionId: electionId,
            voterId: voterId,
            fieldKey: fieldKey,
            value: value,
            actor: actor,
          ));

  /// Firestore rejections surface as exceptions; the domain only speaks Failure.
  /// A permission-denied is the security rules doing their job, so it is
  /// reported as such rather than as a generic server error.
  Future<Either<Failure, void>> _guard(Future<void> Function() write) async {
    try {
      await write();
      return const Right(null);
    } on Exception catch (error) {
      if (error.toString().contains('permission-denied')) {
        return const Left(PermissionFailure());
      }
      return Left(ServerFailure(error.toString()));
    }
  }
}

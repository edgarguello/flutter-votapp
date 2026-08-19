import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../../domain/entities/voter.dart';
import '../../domain/repositories/voters_repository.dart';
import '../sources/in_memory_voters_source.dart';

@LazySingleton(as: VotersRepository)
class VotersRepositoryImpl implements VotersRepository {
  final InMemoryVotersSource _source;
  const VotersRepositoryImpl(this._source);

  @override
  Stream<List<Voter>> watchVoters({
    required String electionId,
    required Viewer viewer,
  }) {
    return _source.watch().map(
          (voters) =>
              voters.where((voter) => _withinCeiling(voter, viewer)).toList(),
        );
  }

  /// The access ceiling. Against Firestore this becomes a Filter.or of composite
  /// Filter.and clauses built from viewer.sectors — never a client-side pass.
  bool _withinCeiling(Voter voter, Viewer viewer) {
    if (viewer.seesWholeRoll) return true;
    if (viewer.sectors.isEmpty) return false;
    return viewer.sectors.any(
      (sector) => sector.entries.every(
        (condition) => switch (condition.key) {
          'career' => voter.career == condition.value,
          'campus' => voter.campus == condition.value,
          _ => voter.customData[condition.key] == condition.value,
        },
      ),
    );
  }

  @override
  Future<Either<Failure, void>> setVoteOption({
    required String electionId,
    required String voterId,
    required String? voteOptionId,
    required Viewer actor,
  }) async {
    try {
      _source.setVoteOption(
        voterId: voterId,
        voteOptionId: voteOptionId,
        actorId: actor.uid,
        actorName: actor.displayName,
      );
      return const Right(null);
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addToCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  }) async {
    try {
      _source.addToCharge(
        voterId: voterId,
        memberId: memberId,
        memberName: memberName,
        actorName: actor.displayName,
      );
      return const Right(null);
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateField({
    required String electionId,
    required String voterId,
    required String fieldKey,
    required String value,
    required Viewer actor,
  }) async {
    try {
      _source.updateField(
        voterId: voterId,
        fieldKey: fieldKey,
        value: value,
        actorName: actor.displayName,
      );
      return const Right(null);
    } on Exception catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }
}

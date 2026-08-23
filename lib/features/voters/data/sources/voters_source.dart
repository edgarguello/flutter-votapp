import '../../../auth/domain/entities/viewer.dart';
import '../../domain/entities/voter.dart';

/// What the repository needs from a backend. Two implementations exist: the
/// Firestore one the app runs on, and an in-memory one the tests run on.
abstract class VotersSource {
  Stream<List<Voter>> watch({
    required String electionId,
    required Viewer viewer,
  });

  Future<void> setVoteOption({
    required String electionId,
    required String voterId,
    required String? voteOptionId,
    required Viewer actor,
  });

  Future<void> addToCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  });

  Future<void> removeFromCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  });

  Future<void> updateField({
    required String electionId,
    required String voterId,
    required String fieldKey,
    required String value,
    required Viewer actor,
  });
}

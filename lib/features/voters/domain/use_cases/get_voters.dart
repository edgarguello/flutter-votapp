import 'package:injectable/injectable.dart';

import '../../../auth/domain/entities/viewer.dart';
import '../entities/voter.dart';
import '../repositories/voters_repository.dart';

@injectable
class GetVoters {
  final VotersRepository _repository;
  const GetVoters(this._repository);

  Stream<List<Voter>> execute({
    required String electionId,
    required Viewer viewer,
  }) =>
      _repository.watchVoters(electionId: electionId, viewer: viewer);
}

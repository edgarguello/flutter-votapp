import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../repositories/voters_repository.dart';

@injectable
class UpdateVoterField {
  final VotersRepository _repository;
  const UpdateVoterField(this._repository);

  Future<Either<Failure, void>> execute({
    required String electionId,
    required String voterId,
    required String fieldKey,
    required String value,
    required Viewer actor,
  }) async {
    if (!_mayEdit(fieldKey, actor)) {
      return const Left(PermissionFailure(ErrorMessages.permission));
    }
    return _repository.updateField(
      electionId: electionId,
      voterId: voterId,
      fieldKey: fieldKey,
      value: value,
      actor: actor,
    );
  }

  bool _mayEdit(String fieldKey, Viewer actor) => switch (fieldKey) {
        FirestoreFields.phone => actor.canEditPhone,
        ConfigStrings.defaultCustomColumnFieldKey => actor.canEditObs,
        _ => actor.canEditElectionColumns,
      };
}

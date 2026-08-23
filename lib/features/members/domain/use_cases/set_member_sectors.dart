import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../repositories/members_repository.dart';

@injectable
class SetMemberSectors {
  final MembersRepository _repository;
  const SetMemberSectors(this._repository);

  /// Firestore caps a disjunction at 30 clauses and each sector is one clause,
  /// so the roll query breaks outright past that. Capped well below to leave
  /// room for the other conditions the query carries.
  static const maxSectorsPerMember = 10;

  Future<Either<Failure, void>> execute({
    required String electionId,
    required String uid,
    required List<Map<String, String>> sectors,
    required Viewer actor,
  }) async {
    if (!actor.canManageMembers) {
      return const Left(PermissionFailure(MemberStrings.cannotManageMembers));
    }
    if (sectors.length > maxSectorsPerMember) {
      return const Left(PermissionFailure(MemberStrings.tooManySectors));
    }
    if (sectors.any((sector) => sector.isEmpty)) {
      return const Left(PermissionFailure(MemberStrings.emptySector));
    }
    return _repository.setSectors(
        electionId: electionId, uid: uid, sectors: sectors);
  }
}

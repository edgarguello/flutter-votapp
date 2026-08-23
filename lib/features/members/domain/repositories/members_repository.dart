import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/constants/role_constants.dart';
import '../entities/member.dart';

abstract class MembersRepository {
  Stream<List<Member>> watchMembers(String electionId);

  Future<Either<Failure, void>> setRole({
    required String electionId,
    required String uid,
    required Role role,
  });

  Future<Either<Failure, void>> setSectors({
    required String electionId,
    required String uid,
    required List<Map<String, String>> sectors,
  });

  Future<Either<Failure, void>> setCanViewCounts({
    required String electionId,
    required String uid,
    required bool canViewCounts,
  });
}

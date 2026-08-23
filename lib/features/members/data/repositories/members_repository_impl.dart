import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/role_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/member.dart';
import '../../domain/repositories/members_repository.dart';
import '../sources/members_source.dart';

@LazySingleton(as: MembersRepository)
class MembersRepositoryImpl implements MembersRepository {
  final MembersSource _source;
  const MembersRepositoryImpl(this._source);

  @override
  Stream<List<Member>> watchMembers(String electionId) =>
      _source.watch(electionId);

  @override
  Future<Either<Failure, void>> setRole({
    required String electionId,
    required String uid,
    required Role role,
  }) =>
      _guard(() =>
          _source.setRole(electionId: electionId, uid: uid, role: role));

  @override
  Future<Either<Failure, void>> setSectors({
    required String electionId,
    required String uid,
    required List<Map<String, String>> sectors,
  }) =>
      _guard(() => _source.setSectors(
          electionId: electionId, uid: uid, sectors: sectors));

  @override
  Future<Either<Failure, void>> setCanViewCounts({
    required String electionId,
    required String uid,
    required bool canViewCounts,
  }) =>
      _guard(() => _source.setCanViewCounts(
          electionId: electionId, uid: uid, canViewCounts: canViewCounts));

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

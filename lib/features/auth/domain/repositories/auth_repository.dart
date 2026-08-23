import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/session.dart';

abstract class AuthRepository {
  /// Live session for one election: reacts both to signing in and out, and to
  /// somebody granting this user a role while they sit on the waiting screen.
  Stream<Session> watchSession(String electionId);

  Future<Either<Failure, void>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  });

  /// Joins the election as noRole. Nothing is visible until someone grants
  /// a real role.
  Future<Either<Failure, void>> joinElection({
    required String electionId,
    required String firstName,
    required String lastName,
  });

  Future<void> signOut();
}

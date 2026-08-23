import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../sources/auth_firebase_source.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthFirebaseSource _source;
  const AuthRepositoryImpl(this._source);

  @override
  Stream<Session> watchSession(String electionId) =>
      _source.watchSession(electionId);

  @override
  Future<Either<Failure, void>> signIn({
    required String email,
    required String password,
  }) =>
      _guard(() => _source.signIn(email: email, password: password));

  @override
  Future<Either<Failure, void>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) =>
      _guard(() => _source.register(email: email, password: password));

  @override
  Future<Either<Failure, void>> joinElection({
    required String electionId,
    required String firstName,
    required String lastName,
  }) =>
      _guard(() => _source.joinElection(
            electionId: electionId,
            firstName: firstName,
            lastName: lastName,
          ));

  @override
  Future<void> signOut() => _source.signOut();

  /// Firebase error codes become sentences the user can act on. A raw
  /// "invalid-credential" in the interface helps nobody.
  Future<Either<Failure, void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Right(null);
    } on fb.FirebaseAuthException catch (error) {
      return Left(AuthFailure(switch (error.code) {
        'invalid-email' => AuthStrings.invalidEmail,
        'user-disabled' => AuthStrings.userDisabled,
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          AuthStrings.wrongCredentials,
        'email-already-in-use' => AuthStrings.emailInUse,
        'weak-password' => AuthStrings.weakPassword,
        'too-many-requests' => AuthStrings.tooManyAttempts,
        'network-request-failed' => AuthStrings.networkError,
        _ => AuthStrings.genericAuthError,
      }));
    } on Exception catch (error) {
      if (error.toString().contains('permission-denied')) {
        return const Left(PermissionFailure());
      }
      return Left(ServerFailure(error.toString()));
    }
  }
}

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failure.dart';
import '../entities/session.dart';
import '../repositories/auth_repository.dart';

@injectable
class WatchSession {
  final AuthRepository _repository;
  const WatchSession(this._repository);

  Stream<Session> execute(String electionId) =>
      _repository.watchSession(electionId);
}

@injectable
class SignIn {
  final AuthRepository _repository;
  const SignIn(this._repository);

  Future<Either<Failure, void>> execute({
    required String email,
    required String password,
  }) =>
      _repository.signIn(email: email, password: password);
}

@injectable
class Register {
  final AuthRepository _repository;
  const Register(this._repository);

  Future<Either<Failure, void>> execute({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) =>
      _repository.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
      );
}

@injectable
class JoinElection {
  final AuthRepository _repository;
  const JoinElection(this._repository);

  Future<Either<Failure, void>> execute({
    required String electionId,
    required String firstName,
    required String lastName,
  }) =>
      _repository.joinElection(
        electionId: electionId,
        firstName: firstName,
        lastName: lastName,
      );
}

@injectable
class SignOut {
  final AuthRepository _repository;
  const SignOut(this._repository);

  Future<void> execute() => _repository.signOut();
}

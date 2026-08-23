part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class _SessionChanged extends AuthEvent {
  final Session session;
  const _SessionChanged(this.session);
  @override
  List<Object?> get props => [session];
}

final class SignInRequested extends AuthEvent {
  final String email;
  final String password;
  const SignInRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

final class RegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  const RegisterRequested({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
  });
  @override
  List<Object?> get props => [email, password, firstName, lastName];
}

final class JoinElectionRequested extends AuthEvent {
  final String firstName;
  final String lastName;
  const JoinElectionRequested({
    required this.firstName,
    required this.lastName,
  });
  @override
  List<Object?> get props => [firstName, lastName];
}

final class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

final class AuthErrorDismissed extends AuthEvent {
  const AuthErrorDismissed();
}

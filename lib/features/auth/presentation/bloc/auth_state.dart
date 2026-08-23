part of 'auth_bloc.dart';

class AuthState extends Equatable {
  final Session session;

  /// False until Firebase reports whether there is a stored session. The gate
  /// holds a splash meanwhile — rendering the login screen first would flash it
  /// at every reload for a user who is already signed in.
  final bool resolved;

  /// True while a sign-in, registration or join is in flight, so the form can
  /// disable itself instead of letting the user fire it twice.
  final bool busy;

  final String? errorMessage;

  const AuthState({
    this.session = const SignedOut(),
    this.resolved = false,
    this.busy = false,
    this.errorMessage,
  });

  AuthState copyWith({
    Session? session,
    bool? resolved,
    bool? busy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      session: session ?? this.session,
      resolved: resolved ?? this.resolved,
      busy: busy ?? this.busy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [session, resolved, busy, errorMessage];
}

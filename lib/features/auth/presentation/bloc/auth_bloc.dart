import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/session.dart';
import '../../domain/use_cases/auth_use_cases.dart';

part 'auth_event.dart';
part 'auth_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final WatchSession _watchSession;
  final SignIn _signIn;
  final Register _register;
  final JoinElection _joinElection;
  final SignOut _signOut;

  final String _electionId;

  StreamSubscription<Session>? _sessionSub;

  /// Held so a fresh registration can create the member document with the name
  /// the user typed: Firebase Auth does not carry it.
  ({String firstName, String lastName})? _pendingProfile;

  AuthBloc({
    required WatchSession watchSession,
    required SignIn signIn,
    required Register register,
    required JoinElection joinElection,
    required SignOut signOut,
    @factoryParam required String electionId,
  })  : _watchSession = watchSession,
        _signIn = signIn,
        _register = register,
        _joinElection = joinElection,
        _signOut = signOut,
        _electionId = electionId,
        super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<_SessionChanged>(_onSessionChanged);
    on<SignInRequested>(_onSignIn);
    on<RegisterRequested>(_onRegister);
    on<JoinElectionRequested>(_onJoin);
    on<SignOutRequested>((_, _) => _signOut.execute());
    on<AuthErrorDismissed>(
        (_, emit) => emit(state.copyWith(clearError: true)));
  }

  @override
  Future<void> close() async {
    await _sessionSub?.cancel();
    return super.close();
  }

  void _onStarted(AuthStarted event, Emitter<AuthState> emit) {
    _sessionSub?.cancel();
    _sessionSub = _watchSession.execute(_electionId).listen(
          (session) => add(_SessionChanged(session)),
        );
  }

  Future<void> _onSessionChanged(
    _SessionChanged event,
    Emitter<AuthState> emit,
  ) async {
    // Right after registering, the user is signed in but not a member yet.
    // Joining immediately keeps them from having to fill their name twice.
    final profile = _pendingProfile;
    if (event.session is NotAMember && profile != null) {
      _pendingProfile = null;
      final result = await _joinElection.execute(
        electionId: _electionId,
        firstName: profile.firstName,
        lastName: profile.lastName,
      );

      // On success the stream fires again with the membership and that
      // emission is the one that counts. Only a failure has to be reported
      // here — otherwise the gate would wait on a spinner that never resolves.
      final failure = result.fold((failure) => failure.message, (_) => null);
      if (failure == null) return;

      emit(state.copyWith(
        session: event.session,
        resolved: true,
        busy: false,
        errorMessage: failure,
      ));
      return;
    }

    emit(state.copyWith(
      session: event.session,
      resolved: true,
      busy: false,
      clearError: true,
    ));
  }

  Future<void> _onSignIn(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, clearError: true));
    final result =
        await _signIn.execute(email: event.email, password: event.password);
    result.fold(
      (failure) =>
          emit(state.copyWith(busy: false, errorMessage: failure.message)),
      // Success is not emitted here: the session stream reports it, and that is
      // the single source of truth for who is signed in.
      (_) {},
    );
  }

  Future<void> _onRegister(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, clearError: true));
    _pendingProfile =
        (firstName: event.firstName, lastName: event.lastName);

    final result = await _register.execute(
      email: event.email,
      password: event.password,
      firstName: event.firstName,
      lastName: event.lastName,
    );
    result.fold(
      (failure) {
        _pendingProfile = null;
        emit(state.copyWith(busy: false, errorMessage: failure.message));
      },
      (_) {},
    );
  }

  Future<void> _onJoin(
    JoinElectionRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, clearError: true));
    final result = await _joinElection.execute(
      electionId: _electionId,
      firstName: event.firstName,
      lastName: event.lastName,
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(busy: false, errorMessage: failure.message)),
      (_) => emit(state.copyWith(busy: false)),
    );
  }
}

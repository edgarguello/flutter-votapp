import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/role_constants.dart';
import '../../../../core/injection/injection.dart';
import '../../../shell/presentation/pages/election_shell_page.dart';
import '../../domain/entities/session.dart';
import '../bloc/auth_bloc.dart';
import '../pages/join_election_page.dart';
import '../pages/auth_entry_page.dart';
import '../pages/waiting_page.dart';

/// Decides which app the user is in. Every screen below this point can assume
/// there is a real session with a real role — no widget needs to null-check it.
class AuthGate extends StatelessWidget {
  final String electionId;
  final String electionName;

  const AuthGate({
    super.key,
    required this.electionId,
    required this.electionName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<AuthBloc>(param1: electionId)..add(const AuthStarted()),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (!state.resolved) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return switch (state.session) {
            SignedOut() => const AuthEntryPage(),
            NotAMember() => JoinElectionPage(electionName: electionName),
            SignedIn(:final viewer) when viewer.role == Role.noRole =>
              WaitingPage(displayName: viewer.displayName),
            SignedIn(:final viewer) => ElectionShellPage(
                electionId: electionId,
                electionName: electionName,
                viewer: viewer,
                onSignOut: () =>
                    context.read<AuthBloc>().add(const SignOutRequested()),
              ),
          };
        },
      ),
    );
  }
}

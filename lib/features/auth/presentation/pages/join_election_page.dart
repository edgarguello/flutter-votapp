import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_scaffold.dart';

/// For an account that exists but is not part of this election yet — someone
/// who registered against another election, or whose join did not complete.
class JoinElectionPage extends StatefulWidget {
  final String electionName;
  const JoinElectionPage({super.key, required this.electionName});

  @override
  State<JoinElectionPage> createState() => _JoinElectionPageState();
}

class _JoinElectionPageState extends State<JoinElectionPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return AuthScaffold(
          title: AuthStrings.joinTitle,
          subtitle: '${widget.electionName}\n\n${AuthStrings.joinBody}',
          children: [
            if (state.errorMessage != null)
              AuthErrorBanner(state.errorMessage!),
            Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _firstName,
                      autofocus: true,
                      decoration: const InputDecoration(
                          labelText: AuthStrings.firstName),
                      validator: (value) => AuthValidators.required(
                          value, AuthStrings.nameRequired),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _lastName,
                      decoration: const InputDecoration(
                          labelText: AuthStrings.lastName),
                      validator: (value) => AuthValidators.required(
                          value, AuthStrings.lastNameRequired),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: state.busy
                  ? null
                  : () {
                      if (!_formKey.currentState!.validate()) return;
                      context.read<AuthBloc>().add(JoinElectionRequested(
                            firstName: _firstName.text.trim(),
                            lastName: _lastName.text.trim(),
                          ));
                    },
              child: const Text(AuthStrings.join),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () =>
                  context.read<AuthBloc>().add(const SignOutRequested()),
              child: const Text(AuthStrings.signOut),
            ),
          ],
        );
      },
    );
  }
}

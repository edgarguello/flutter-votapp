import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_scaffold.dart';

class LoginPage extends StatefulWidget {
  /// Switching to registration is the parent's decision, not a pushed route:
  /// a route would sit on top of the gate and hide the app once the session
  /// changes underneath it.
  final VoidCallback onGoToRegister;

  const LoginPage({super.key, required this.onGoToRegister});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(AuthState state) {
    if (state.busy) return;
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(SignInRequested(
          email: _email.text.trim(),
          password: _password.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return AuthScaffold(
          title: AuthStrings.signInTitle,
          children: [
            if (state.errorMessage != null)
              AuthErrorBanner(state.errorMessage!),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _email,
                    autofocus: true,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.username],
                    decoration:
                        const InputDecoration(labelText: AuthStrings.email),
                    validator: AuthValidators.email,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    autofillHints: const [AutofillHints.password],
                    decoration:
                        const InputDecoration(labelText: AuthStrings.password),
                    validator: AuthValidators.password,
                    // Enter submits: this form is typed dozens of times a day.
                    onFieldSubmitted: (_) => _submit(state),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: state.busy ? null : () => _submit(state),
              child: state.busy
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(AuthStrings.signIn),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: state.busy ? null : widget.onGoToRegister,
              child: const Text(AuthStrings.goToRegister),
            ),
          ],
        );
      },
    );
  }
}

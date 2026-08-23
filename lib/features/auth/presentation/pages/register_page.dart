import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_scaffold.dart';

/// Registration is open to anyone. It creates the account and nothing else:
/// the new user lands as noRole and sees the waiting screen until somebody
/// grants them a role.
class RegisterPage extends StatefulWidget {
  final VoidCallback onGoToSignIn;

  const RegisterPage({super.key, required this.onGoToSignIn});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(AuthState state) {
    if (state.busy) return;
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(RegisterRequested(
          email: _email.text.trim(),
          password: _password.text,
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return AuthScaffold(
          title: AuthStrings.registerTitle,
          subtitle:
              'Después de registrarte, un administrador o coordinador te va a '
              'asignar un rol.',
          children: [
            if (state.errorMessage != null)
              AuthErrorBanner(state.errorMessage!),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  Row(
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
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration:
                        const InputDecoration(labelText: AuthStrings.email),
                    validator: AuthValidators.email,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration:
                        const InputDecoration(labelText: AuthStrings.password),
                    validator: AuthValidators.password,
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
                  : const Text(AuthStrings.register),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: state.busy ? null : widget.onGoToSignIn,
              child: const Text(AuthStrings.goToSignIn),
            ),
          ],
        );
      },
    );
  }
}

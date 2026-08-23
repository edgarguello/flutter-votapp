import 'package:flutter/material.dart';

import 'login_page.dart';
import 'register_page.dart';

/// The signed-out entry point. Login and registration swap in place instead of
/// stacking routes: a pushed route survives the session changing beneath it,
/// which left a freshly registered user staring at the form they just
/// submitted while the app was already running behind it.
class AuthEntryPage extends StatefulWidget {
  const AuthEntryPage({super.key});

  @override
  State<AuthEntryPage> createState() => _AuthEntryPageState();
}

class _AuthEntryPageState extends State<AuthEntryPage> {
  bool _registering = false;

  @override
  Widget build(BuildContext context) {
    return _registering
        ? RegisterPage(
            onGoToSignIn: () => setState(() => _registering = false))
        : LoginPage(
            onGoToRegister: () => setState(() => _registering = true));
  }
}

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/injection/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/widgets/auth_gate.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await configureDependencies();
  runApp(const VotappApp());
}

class VotappApp extends StatelessWidget {
  const VotappApp({super.key});

  /// Single election for now. Choosing among several is the superUser flow,
  /// which comes later; until then the app opens straight into this one.
  static const electionId = 'demo';
  static const electionName = 'Elección de Centro de Estudiantes 2026';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Votapp',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const AuthGate(
        electionId: electionId,
        electionName: electionName,
      ),
    );
  }
}

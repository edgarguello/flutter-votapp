import 'package:flutter/material.dart';

import 'core/injection/injection.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase.initializeApp() goes here once flutterfire configure has run.
  await configureDependencies();
  runApp(const VotappApp());
}

class VotappApp extends StatelessWidget {
  const VotappApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Votapp',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const Scaffold(
        body: Center(child: Text('Votapp')),
      ),
    );
  }
}

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/constants/role_constants.dart';
import 'core/injection/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/entities/viewer.dart';
import 'features/voters/presentation/pages/voters_page.dart';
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Votapp',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: VotersPage(
        electionId: 'demo',
        electionName: 'Elección de Centro de Estudiantes 2026',
        // Stand-in session until the auth feature lands. A punter with two
        // sectors and no permission to see the counts — the most restricted
        // view, which is the one worth developing against.
        viewer: const Viewer(
          uid: 'u_atilio',
          displayName: 'Atilio Ramírez',
          role: Role.punter,
          sectors: [
            {'career': 'IIN', 'campus': 'Central'},
            {'career': 'Medicina'},
          ],
        ),
      ),
    );
  }
}

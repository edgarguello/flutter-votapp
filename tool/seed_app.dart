import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:votapp/core/constants/app_strings.dart';
import 'package:votapp/core/constants/firebase_constants.dart';
import 'package:votapp/core/theme/app_colors.dart';
import 'package:votapp/features/election_config/data/models/config_models.dart';
import 'package:votapp/features/election_config/data/sources/in_memory_config_source.dart';
import 'package:votapp/features/voters/data/models/voter_model.dart';
import 'package:votapp/features/voters/data/sources/in_memory_voters_source.dart';
import 'package:votapp/firebase_options.dart';

/// One-off tool that loads a demo election into Firestore: the election header,
/// its four default vote options, the OBS column, and the 24 sample voters.
///
/// Run it with:
///   flutter run -d chrome -t tool/seed_app.dart
///
/// It signs in as an existing superUser, because the security rules only let a
/// superUser create elections and import a roll. It is idempotent: running it
/// twice overwrites the same documents instead of duplicating them.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SeedApp());
}

const kElectionId = 'demo';
const kElectionName = 'Elección de Centro de Estudiantes 2026';

class SeedApp extends StatefulWidget {
  const SeedApp({super.key});

  @override
  State<SeedApp> createState() => _SeedAppState();
}

class _SeedAppState extends State<SeedApp> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _log = <String>[];
  bool _running = false;

  void _say(String line) => setState(() => _log.add(line));

  Future<void> _run() async {
    setState(() {
      _running = true;
      _log.clear();
    });

    try {
      _say('Iniciando sesión...');
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      final uid = credential.user!.uid;
      _say('Sesión iniciada como $uid');

      final firestore = FirebaseFirestore.instance;

      final superUser = await firestore
          .collection(FirestoreCollections.superUsers)
          .doc(uid)
          .get();
      if (!superUser.exists) {
        _say('ERROR: no existe /superUsers/$uid.');
        _say('Creá ese documento en la consola de Firebase y volvé a intentar.');
        setState(() => _running = false);
        return;
      }

      final election = firestore
          .collection(FirestoreCollections.elections)
          .doc(kElectionId);

      await election.set({
        FirestoreFields.name: kElectionName,
        FirestoreFields.description: 'Elección de prueba cargada por el seed',
        FirestoreFields.status: 'active',
        FirestoreFields.createdBy: uid,
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      });
      _say('Elección "$kElectionName" creada.');

      final config = InMemoryConfigSource();

      for (final option in config.voteOptions) {
        await election
            .collection(FirestoreCollections.voteOptions)
            .doc(option.id)
            .set(VoteOptionModel.toJson(option));
      }
      _say('${config.voteOptions.length} opciones de voto creadas: '
          '${ConfigStrings.defaultVoteOptions.join(", ")}');

      for (final column in config.customColumns) {
        await election
            .collection(FirestoreCollections.customColumns)
            .doc(column.id)
            .set(CustomColumnModel.toJson(column));
      }
      _say('${config.customColumns.length} columnas personalizadas creadas.');

      // The superUser bypasses membership, but the app still reads a member
      // document to know the display name, so give them one as admin.
      await election.collection(FirestoreCollections.members).doc(uid).set({
        FirestoreFields.uid: uid,
        FirestoreFields.email: _email.text.trim(),
        FirestoreFields.firstName: 'Super',
        FirestoreFields.lastName: 'Usuario',
        FirestoreFields.role: 'admin',
        FirestoreFields.sectors: <Map<String, String>>[],
        FirestoreFields.canViewCounts: true,
        FirestoreFields.active: true,
        FirestoreFields.invitedBy: uid,
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      });
      _say('Miembro admin creado para el superUsuario.');

      final voters = InMemoryVotersSource().current;
      final batch = firestore.batch();
      for (final voter in voters) {
        batch.set(
          election.collection(FirestoreCollections.voters).doc(voter.id),
          VoterModel.toJson(voter),
        );
      }
      await batch.commit();
      _say('${voters.length} empadronados importados.');
      _say('');
      _say('Listo. Ya podés correr la app normal.');
    } on FirebaseException catch (error) {
      _say('ERROR ${error.code}: ${error.message}');
    } finally {
      setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Seed de Votapp',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Iniciá sesión con la cuenta de superUsuario.'),
                const SizedBox(height: 16),
                TextField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _running ? null : _run,
                  child: Text(_running ? 'Cargando...' : 'Cargar datos'),
                ),
                const SizedBox(height: 16),
                for (final line in _log)
                  Text(line,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: line.startsWith('ERROR')
                            ? AppColors.error
                            : AppColors.onSurface,
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

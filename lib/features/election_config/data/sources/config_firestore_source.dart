import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../domain/entities/custom_column.dart';
import '../../domain/entities/vote_option.dart';
import '../models/config_models.dart';
import 'config_source.dart';

@LazySingleton(as: ConfigSource)
class ConfigFirestoreSource implements ConfigSource {
  final FirebaseFirestore _firestore;
  const ConfigFirestoreSource(this._firestore);

  DocumentReference<Map<String, dynamic>> _election(String electionId) =>
      _firestore.collection(FirestoreCollections.elections).doc(electionId);

  @override
  Stream<List<VoteOption>> watchVoteOptions(String electionId) {
    return _election(electionId)
        .collection(FirestoreCollections.voteOptions)
        .orderBy(FirestoreFields.order)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(VoteOptionModel.fromDoc).toList());
  }

  @override
  Stream<List<CustomColumn>> watchCustomColumns(String electionId) {
    return _election(electionId)
        .collection(FirestoreCollections.customColumns)
        .orderBy(FirestoreFields.order)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(CustomColumnModel.fromDoc).toList());
  }
}

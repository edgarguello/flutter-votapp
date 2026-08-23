import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/constants/role_constants.dart';
import '../../domain/entities/member.dart';
import '../models/member_model.dart';
import 'members_source.dart';

@LazySingleton(as: MembersSource)
class MembersFirestoreSource implements MembersSource {
  final FirebaseFirestore _firestore;
  const MembersFirestoreSource(this._firestore);

  CollectionReference<Map<String, dynamic>> _members(String electionId) =>
      _firestore
          .collection(FirestoreCollections.elections)
          .doc(electionId)
          .collection(FirestoreCollections.members);

  @override
  Stream<List<Member>> watch(String electionId) => _members(electionId)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(MemberModel.fromDoc).toList());

  @override
  Future<void> setRole({
    required String electionId,
    required String uid,
    required Role role,
  }) {
    return _members(electionId).doc(uid).update({
      FirestoreFields.role: role.name,
      // A demoted member keeps no access they should no longer have.
      if (role == Role.noRole) ...{
        FirestoreFields.sectors: <Map<String, String>>[],
        FirestoreFields.canViewCounts: false,
      },
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> setSectors({
    required String electionId,
    required String uid,
    required List<Map<String, String>> sectors,
  }) {
    return _members(electionId).doc(uid).update({
      FirestoreFields.sectors: sectors,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> setCanViewCounts({
    required String electionId,
    required String uid,
    required bool canViewCounts,
  }) {
    return _members(electionId).doc(uid).update({
      FirestoreFields.canViewCounts: canViewCounts,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }
}

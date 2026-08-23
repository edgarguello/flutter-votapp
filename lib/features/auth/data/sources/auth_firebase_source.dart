import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/constants/role_constants.dart';
import '../../../members/data/models/member_model.dart';
import '../../domain/entities/session.dart';
import '../../domain/entities/viewer.dart';

@LazySingleton()
class AuthFirebaseSource {
  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  const AuthFirebaseSource(this._auth, this._firestore);

  /// Session for one election, recomputed whenever the account, the superUser
  /// document or the member document changes.
  ///
  /// The member document is watched, not read once: a coordinator granting a
  /// role has to move the user off the waiting screen without them reloading.
  Stream<Session> watchSession(String electionId) {
    return _auth.authStateChanges().switchMap((user) {
      if (user == null) return Stream<Session>.value(const SignedOut());

      final superUserDoc = _firestore
          .collection(FirestoreCollections.superUsers)
          .doc(user.uid)
          .snapshots();

      final memberDoc = _firestore
              .collection(FirestoreCollections.elections)
              .doc(electionId)
              .collection(FirestoreCollections.members)
              .doc(user.uid)
              .snapshots()
              .cast<DocumentSnapshot<Map<String, dynamic>>?>()
              // A user who is not a member gets permission-denied rather than
              // an empty document. That is a normal state, not a crash.
              .onErrorReturn(null);

      return Rx.combineLatest2(
        superUserDoc,
        memberDoc,
        (DocumentSnapshot<Map<String, dynamic>> superUser,
            DocumentSnapshot<Map<String, dynamic>>? member) {
          final email = user.email ?? '';

          if (member == null || !member.exists) {
            // A superUser is above every election and never needs a member
            // document, so they are let in even without one.
            if (superUser.exists) {
              return SignedIn(_superUserViewer(superUser, user.uid, email));
            }
            return NotAMember(uid: user.uid, email: email);
          }

          final memberData = MemberModel.fromDoc(member);
          return SignedIn(Viewer(
            uid: user.uid,
            displayName: memberData.displayName,
            role: memberData.role,
            sectors: memberData.sectors,
            canViewCounts: memberData.canViewCounts,
            isSuperUser: superUser.exists,
          ));
        },
      );
    });
  }

  Viewer _superUserViewer(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String uid,
    String email,
  ) {
    final data = doc.data() ?? const {};
    final name = [
      data[FirestoreFields.firstName] as String? ?? '',
      data[FirestoreFields.lastName] as String? ?? '',
    ].join(' ').trim();

    return Viewer(
      uid: uid,
      displayName: name.isEmpty ? email : name,
      role: Role.admin,
      sectors: const [],
      canViewCounts: true,
      isSuperUser: true,
    );
  }

  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
  }

  /// Creates the caller's own member document, always as noRole. The security
  /// rules enforce the same shape, so a crafted request cannot self-promote.
  Future<void> joinElection({
    required String electionId,
    required String firstName,
    required String lastName,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection(FirestoreCollections.elections)
        .doc(electionId)
        .collection(FirestoreCollections.members)
        .doc(user.uid)
        .set({
      FirestoreFields.uid: user.uid,
      FirestoreFields.email: user.email ?? '',
      FirestoreFields.firstName: firstName,
      FirestoreFields.lastName: lastName,
      FirestoreFields.role: Role.noRole.name,
      FirestoreFields.sectors: <Map<String, String>>[],
      FirestoreFields.canViewCounts: false,
      FirestoreFields.active: true,
      FirestoreFields.invitedBy: user.uid,
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }

  Future<void> signOut() => _auth.signOut();
}

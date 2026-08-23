import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../../domain/entities/voter.dart';
import '../models/voter_model.dart';
import 'voters_source.dart';

@LazySingleton(as: VotersSource)
class VotersFirestoreSource implements VotersSource {
  final FirebaseFirestore _firestore;
  const VotersFirestoreSource(this._firestore);

  CollectionReference<Map<String, dynamic>> _voters(String electionId) =>
      _firestore
          .collection(FirestoreCollections.elections)
          .doc(electionId)
          .collection(FirestoreCollections.voters);

  @override
  Stream<List<Voter>> watch({
    required String electionId,
    required Viewer viewer,
  }) {
    return _query(electionId, viewer)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(VoterModel.fromDoc).toList());
  }

  /// The access ceiling becomes a query constraint, never a client-side pass:
  /// data the viewer may not see must not reach the device.
  ///
  /// Each sector is an AND of category conditions; the sectors are ORed
  /// together. Firestore caps a disjunction at 30 clauses, so the sectors a
  /// coordinator may assign have to stay well under that.
  Query<Map<String, dynamic>> _query(String electionId, Viewer viewer) {
    final base = _voters(electionId).orderBy(FirestoreFields.number);

    if (viewer.seesWholeRoll) return base;
    if (viewer.sectors.isEmpty) {
      // No sectors granted yet: return nothing rather than everything.
      return base.where(FirestoreFields.id, isEqualTo: '__none__');
    }

    final sectorFilters = viewer.sectors.map(_sectorFilter).toList();
    return base.where(
      sectorFilters.length == 1
          ? sectorFilters.first
          : Filter.or(
              sectorFilters[0],
              sectorFilters[1],
              sectorFilters.length > 2 ? sectorFilters[2] : null,
              sectorFilters.length > 3 ? sectorFilters[3] : null,
              sectorFilters.length > 4 ? sectorFilters[4] : null,
              sectorFilters.length > 5 ? sectorFilters[5] : null,
              sectorFilters.length > 6 ? sectorFilters[6] : null,
              sectorFilters.length > 7 ? sectorFilters[7] : null,
              sectorFilters.length > 8 ? sectorFilters[8] : null,
              sectorFilters.length > 9 ? sectorFilters[9] : null,
            ),
    );
  }

  Filter _sectorFilter(Map<String, String> sector) {
    final conditions = [
      for (final entry in sector.entries)
        Filter(_fieldPathFor(entry.key), isEqualTo: entry.value),
    ];
    if (conditions.length == 1) return conditions.first;
    return Filter.and(
      conditions[0],
      conditions[1],
      conditions.length > 2 ? conditions[2] : null,
      conditions.length > 3 ? conditions[3] : null,
    );
  }

  /// Fixed roll fields live at the top level; anything else the admin defined
  /// lives inside customData.
  String _fieldPathFor(String categoryId) => switch (categoryId) {
        FirestoreFields.career => FirestoreFields.career,
        FirestoreFields.campus => FirestoreFields.campus,
        _ => '${FirestoreFields.customData}.$categoryId',
      };

  @override
  Future<void> setVoteOption({
    required String electionId,
    required String voterId,
    required String? voteOptionId,
    required Viewer actor,
  }) {
    final doc = _voters(electionId).doc(voterId);

    // One transaction: the mark and the assignment it implies must not be able
    // to land separately, or a dropped connection leaves a marked voter with
    // nobody in charge.
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(doc);
      final voter = VoterModel.fromDoc(snapshot);

      final audit = {
        FirestoreFields.updatedById: actor.uid,
        FirestoreFields.updatedByName: actor.displayName,
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      };

      if (voteOptionId == null) {
        // Clearing undoes only the assignment the mark created. A name someone
        // typed in by hand survives.
        if (!voter.wasAutoAssigned(actor.uid)) {
          transaction.update(doc, {
            FirestoreFields.voteOptionId: null,
            ...audit,
          });
          return;
        }

        final index = voter.assignedToIds.indexOf(actor.uid);
        final names = [...voter.assignedToNames]..removeAt(index);

        transaction.update(doc, {
          FirestoreFields.voteOptionId: null,
          FirestoreFields.assignedToIds: FieldValue.arrayRemove([actor.uid]),
          FirestoreFields.autoAssignedIds: FieldValue.arrayRemove([actor.uid]),
          FirestoreFields.assignedToNames: names,
          ...audit,
        });
        return;
      }

      final takingCharge = !voter.isHandledBy(actor.uid);
      transaction.update(doc, {
        FirestoreFields.voteOptionId: voteOptionId,
        if (takingCharge) ...{
          FirestoreFields.assignedToIds: FieldValue.arrayUnion([actor.uid]),
          FirestoreFields.autoAssignedIds: FieldValue.arrayUnion([actor.uid]),
          FirestoreFields.assignedToNames:
              FieldValue.arrayUnion([actor.displayName]),
        },
        ...audit,
      });
    });
  }

  @override
  Future<void> addToCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  }) {
    // Deliberately not written to autoAssignedIds: an assignment made by hand
    // must survive someone clearing the vote option later.
    return _voters(electionId).doc(voterId).update({
      FirestoreFields.assignedToIds: FieldValue.arrayUnion([memberId]),
      FirestoreFields.assignedToNames: FieldValue.arrayUnion([memberName]),
      FirestoreFields.updatedById: actor.uid,
      FirestoreFields.updatedByName: actor.displayName,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> removeFromCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  }) {
    // Also cleared from autoAssignedIds: whoever is taken off by hand should
    // not be re-removed later by an unrelated unmark.
    return _voters(electionId).doc(voterId).update({
      FirestoreFields.assignedToIds: FieldValue.arrayRemove([memberId]),
      FirestoreFields.autoAssignedIds: FieldValue.arrayRemove([memberId]),
      FirestoreFields.assignedToNames: FieldValue.arrayRemove([memberName]),
      FirestoreFields.updatedById: actor.uid,
      FirestoreFields.updatedByName: actor.displayName,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateField({
    required String electionId,
    required String voterId,
    required String fieldKey,
    required String value,
    required Viewer actor,
  }) {
    final path = fieldKey == FirestoreFields.phone
        ? FirestoreFields.phone
        : '${FirestoreFields.customData}.$fieldKey';

    return _voters(electionId).doc(voterId).update({
      path: value,
      FirestoreFields.updatedById: actor.uid,
      FirestoreFields.updatedByName: actor.displayName,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }
}

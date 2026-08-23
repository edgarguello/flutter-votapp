import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../domain/entities/voter.dart';

/// Translation between the Firestore document and the domain entity. Nothing
/// outside this file knows the shape of the document.
abstract final class VoterModel {
  static Voter fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};

    return Voter(
      id: doc.id,
      number: (data[FirestoreFields.number] as num?)?.toInt() ?? 0,
      nationalId: data[FirestoreFields.nationalId] as String? ?? '',
      firstName: data[FirestoreFields.firstName] as String? ?? '',
      lastName: data[FirestoreFields.lastName] as String? ?? '',
      career: data[FirestoreFields.career] as String? ?? '',
      campus: data[FirestoreFields.campus] as String? ?? '',
      phone: data[FirestoreFields.phone] as String?,
      customData: _stringMap(data[FirestoreFields.customData]),
      assignedToIds: _stringList(data[FirestoreFields.assignedToIds]),
      autoAssignedIds: _stringList(data[FirestoreFields.autoAssignedIds]),
      assignedToNames: _stringList(data[FirestoreFields.assignedToNames]),
      voteOptionId: data[FirestoreFields.voteOptionId] as String?,
      updatedByName: data[FirestoreFields.updatedByName] as String?,
      updatedAt: (data[FirestoreFields.updatedAt] as Timestamp?)?.toDate(),
    );
  }

  static Map<String, dynamic> toJson(Voter voter) => {
        FirestoreFields.number: voter.number,
        FirestoreFields.nationalId: voter.nationalId,
        FirestoreFields.firstName: voter.firstName,
        FirestoreFields.lastName: voter.lastName,
        FirestoreFields.career: voter.career,
        FirestoreFields.campus: voter.campus,
        FirestoreFields.phone: voter.phone,
        FirestoreFields.customData: voter.customData,
        FirestoreFields.assignedToIds: voter.assignedToIds,
        FirestoreFields.autoAssignedIds: voter.autoAssignedIds,
        FirestoreFields.assignedToNames: voter.assignedToNames,
        FirestoreFields.voteOptionId: voter.voteOptionId,
        FirestoreFields.updatedByName: voter.updatedByName,
        FirestoreFields.updatedAt: voter.updatedAt == null
            ? null
            : Timestamp.fromDate(voter.updatedAt!),
      };

  /// Firestore hands back untyped lists and maps; a bad import must never
  /// crash the table, so both coercions drop anything unexpected.
  static List<String> _stringList(Object? value) => value is List
      ? value.whereType<String>().toList(growable: false)
      : const [];

  static Map<String, String> _stringMap(Object? value) => value is Map
      ? {
          for (final entry in value.entries)
            if (entry.key is String) '${entry.key}': '${entry.value ?? ''}',
        }
      : const {};
}

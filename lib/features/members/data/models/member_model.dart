import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/constants/role_constants.dart';
import '../../domain/entities/member.dart';

abstract final class MemberModel {
  static Member fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return Member(
      uid: doc.id,
      email: data[FirestoreFields.email] as String? ?? '',
      firstName: data[FirestoreFields.firstName] as String? ?? '',
      lastName: data[FirestoreFields.lastName] as String? ?? '',
      role: Role.fromName(data[FirestoreFields.role] as String?),
      sectors: _sectors(data[FirestoreFields.sectors]),
      canViewCounts: data[FirestoreFields.canViewCounts] as bool? ?? false,
      active: data[FirestoreFields.active] as bool? ?? true,
    );
  }

  /// Stored as a list of maps. Anything malformed is dropped rather than
  /// crashing the screen — a bad sector must not lock an admin out of fixing it.
  static List<Map<String, String>> _sectors(Object? value) {
    if (value is! List) return const [];
    return [
      for (final entry in value)
        if (entry is Map)
          {
            for (final condition in entry.entries)
              if (condition.key is String && condition.value is String)
                '${condition.key}': '${condition.value}',
          },
    ].where((sector) => sector.isNotEmpty).toList();
  }
}

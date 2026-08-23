import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../domain/entities/custom_column.dart';
import '../../domain/entities/vote_option.dart';

abstract final class VoteOptionModel {
  static VoteOption fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return VoteOption(
      id: doc.id,
      label: data[FirestoreFields.label] as String? ?? '',
      colorValue: (data[FirestoreFields.color] as num?)?.toInt() ?? 0xFF8A8A8A,
      order: (data[FirestoreFields.order] as num?)?.toInt() ?? 0,
      isDefault: data[FirestoreFields.isDefault] as bool? ?? false,
    );
  }

}

abstract final class CustomColumnModel {
  static CustomColumn fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return CustomColumn(
      id: doc.id,
      label: data[FirestoreFields.label] as String? ?? '',
      fieldKey: data[FirestoreFields.fieldKey] as String? ?? doc.id,
      type: data[FirestoreFields.type] == CustomColumnType.select.name
          ? CustomColumnType.select
          : CustomColumnType.text,
      options: (data[FirestoreFields.options] as List?)
              ?.whereType<String>()
              .toList() ??
          const [],
      order: (data[FirestoreFields.order] as num?)?.toInt() ?? 0,
    );
  }

}

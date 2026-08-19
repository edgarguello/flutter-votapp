import 'package:equatable/equatable.dart';

enum CustomColumnType { text, select }

/// An extra column the admin defines for one election. Every new election is
/// seeded with OBS, a free-text column punters can edit.
class CustomColumn extends Equatable {
  final String id;
  final String label;
  final String fieldKey;
  final CustomColumnType type;
  final List<String> options;
  final int order;
  final double width;

  const CustomColumn({
    required this.id,
    required this.label,
    required this.fieldKey,
    this.type = CustomColumnType.text,
    this.options = const [],
    required this.order,
    this.width = 140,
  });

  @override
  List<Object?> get props => [id, label, fieldKey, type, options, order, width];
}

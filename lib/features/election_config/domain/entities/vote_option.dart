import 'package:equatable/equatable.dart';

/// A vote option, defined per election by the admin. Never a fixed enum: an
/// election names these after the real movements competing in it.
class VoteOption extends Equatable {
  final String id;
  final String label;

  /// ARGB value picked from the palette. Kept as an int so the domain layer
  /// stays free of Flutter types; presentation resolves it to the row tint.
  final int colorValue;
  final int order;
  final bool isDefault;

  const VoteOption({
    required this.id,
    required this.label,
    required this.colorValue,
    required this.order,
    this.isDefault = false,
  });

  @override
  List<Object?> get props => [id, label, colorValue, order, isDefault];
}

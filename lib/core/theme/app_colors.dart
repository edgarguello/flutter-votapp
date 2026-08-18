import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF1B4DB1);
  static const surface = Color(0xFFF7F8FA);

  /// Fallback tint for a voter with no vote option assigned yet.
  static const unassignedVoteOption = Color(0xFF9E9E9E);

  /// Vote options are defined per election by the admin, so their colors cannot
  /// be hardcoded. This is the palette the admin picks from: hues chosen to stay
  /// distinguishable from each other under the common forms of color blindness,
  /// since a whole row is tinted with the option's color.
  static const voteOptionPalette = <Color>[
    Color(0xFF1565C0), // blue
    Color(0xFFF9A825), // amber
    Color(0xFFE65100), // orange
    Color(0xFF2E7D32), // green
    Color(0xFFC62828), // red
    Color(0xFF6A1B9A), // purple
    Color(0xFF00838F), // teal
    Color(0xFF546E7A), // blue grey
  ];
}

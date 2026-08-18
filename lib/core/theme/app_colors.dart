import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF1B4DB1);
  static const surface = Color(0xFFF7F8FA);

  // Vote status palette — kept in one place so table, chips and charts match.
  static const notContacted = Color(0xFF9E9E9E);
  static const inFavor = Color(0xFF2E7D32);
  static const undecided = Color(0xFFF9A825);
  static const against = Color(0xFFC62828);
  static const wontVote = Color(0xFF6A1B9A);
  static const noResponse = Color(0xFF546E7A);
}

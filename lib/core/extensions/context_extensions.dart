import 'package:flutter/material.dart';

extension ContextExtensions on BuildContext {
  /// Web layout breakpoint — the voter roll renders as a DataTable above it
  /// and as a ListView below it.
  bool get isWide => MediaQuery.sizeOf(this).width >= 900;

  void showError(String message) {
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(message)));
  }
}

extension StringExtensions on String {
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Normalized form used for local search over the voter roll.
  String get searchKey => toLowerCase().trim();
}

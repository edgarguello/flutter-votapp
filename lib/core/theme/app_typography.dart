import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppFonts {
  static const sans = 'Roboto';
  static const condensed = 'RobotoCondensed';

  /// Both families are variable fonts with a `wght` axis. Flutter does not drive
  /// that axis from `fontWeight` alone, so every style declares the variation
  /// explicitly; `fontWeight` stays for semantics and for any fallback font.
  static const w400 = <FontVariation>[FontVariation('wght', 400)];
  static const w500 = <FontVariation>[FontVariation('wght', 500)];
  static const w700 = <FontVariation>[FontVariation('wght', 700)];
}

/// Every text style the app uses. A widget that builds its own TextStyle is a bug.
///
/// lineHeight in the spec is expressed in logical pixels; Flutter's `height` is
/// a multiple of the font size, so each value here is lineHeight / size.
abstract final class AppTypography {
  static const pageTitle = TextStyle(
    fontFamily: AppFonts.condensed,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    fontVariations: AppFonts.w700,
    height: 28 / 22,
    letterSpacing: 0.15,
    color: AppColors.onSurface,
  );

  static const sectionTitle = TextStyle(
    fontFamily: AppFonts.condensed,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    fontVariations: AppFonts.w700,
    height: 26 / 20,
    letterSpacing: 0.15,
    color: AppColors.onSurface,
  );

  static const tableHeader = TextStyle(
    fontFamily: AppFonts.condensed,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    fontVariations: AppFonts.w700,
    height: 16 / 12,
    letterSpacing: 0.5,
    color: AppColors.onSurfaceVariant,
  );

  static const tableCell = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    fontVariations: AppFonts.w400,
    height: 18 / 13,
    letterSpacing: 0.1,
    color: AppColors.onSurface,
  );

  static const tableCellEmphasis = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    fontVariations: AppFonts.w500,
    height: 18 / 13,
    letterSpacing: 0.1,
    color: AppColors.onSurface,
  );

  /// Used only in the cédula cell, where digit alignment down the column matters.
  static const tableCellMonospace = TextStyle(
    fontFamily: AppFonts.condensed,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    fontVariations: AppFonts.w400,
    height: 18 / 13,
    letterSpacing: 0.1,
    fontFeatures: [FontFeature.tabularFigures()],
    color: AppColors.onSurface,
  );

  static const body = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    fontVariations: AppFonts.w400,
    height: 22 / 14,
    letterSpacing: 0.15,
    color: AppColors.onSurface,
  );

  static const caption = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 11.5,
    fontWeight: FontWeight.w400,
    fontVariations: AppFonts.w400,
    height: 16 / 11.5,
    letterSpacing: 0.2,
    color: AppColors.onSurfaceVariant,
  );

  static const buttonLabel = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    fontVariations: AppFonts.w500,
    height: 20 / 13,
    letterSpacing: 0.1,
  );

  /// The "+ Agregarme" pill inside a table row.
  static const smallButtonLabel = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    fontVariations: AppFonts.w400,
    height: 14 / 11,
    letterSpacing: 0.1,
  );

  static const chipLabel = TextStyle(
    fontFamily: AppFonts.condensed,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    fontVariations: AppFonts.w700,
    height: 16 / 11,
    letterSpacing: 0.5,
  );

  /// The per-option counts. Tabular figures so the numbers do not jitter as
  /// they update live during election day.
  static const metricValue = TextStyle(
    fontFamily: AppFonts.condensed,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    fontVariations: AppFonts.w700,
    height: 20 / 19,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const metricLabel = TextStyle(
    fontFamily: AppFonts.condensed,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    fontVariations: AppFonts.w700,
    height: 13 / 11,
    letterSpacing: 0.2,
    color: AppColors.onSurfaceVariant,
  );
}

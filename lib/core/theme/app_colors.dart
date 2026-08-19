import 'package:flutter/material.dart';

/// The three colors a vote option needs. The design system defines an option by
/// all three at once: the base is the chip and header dot, the tint fills a whole
/// table row, and textOnTint is what stays legible on top of that row.
@immutable
class VoteOptionColor {
  final String name;
  final Color base;
  final Color tint;
  final Color textOnTint;

  const VoteOptionColor({
    required this.name,
    required this.base,
    required this.tint,
    this.textOnTint = AppColors.onSurface,
  });
}

abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF2E5C82);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFDCE8F2);
  static const onPrimaryContainer = Color(0xFF193A55);

  // Surfaces
  static const appBackground = Color(0xFFF1EFEC);
  static const surface = Color(0xFFFBFAF9);
  static const surfaceContainer = Color(0xFFF5F3F0);
  static const surfaceContainerHigh = Color(0xFFECEAE6);

  // Content
  static const onSurface = Color(0xFF1C1B1A);
  static const onSurfaceVariant = Color(0xFF4B4844);
  static const textDisabled = Color(0xFFA6A5A4);
  static const outline = Color(0xFF8C8880);
  static const outlineVariant = Color(0xFFDAD6CE);

  /// Text on a dark surface (toast). The spec used a bare `white`; this names it.
  static const onInverseSurface = Color(0xFFFBFAF9);

  static const error = Color(0xFF8C1D18);

  /// Row background when the voter has no vote option marked.
  static const rowUnmarked = Color(0xFFFBFAF9);

  static const shadowBase = Color(0xFF1C1B1A);

  /// The eight colors the admin picks from when defining an election's vote
  /// options. This is the Okabe-Ito set: it stays distinguishable under
  /// protanopia, deuteranopia and tritanopia, which matters because the color
  /// tints an entire row and is the primary way the roll is read at a glance.
  static const voteOptionPalette = <VoteOptionColor>[
    VoteOptionColor(
        name: 'Azul', base: Color(0xFF0072B2), tint: Color(0xFFDDEAF0)),
    VoteOptionColor(
        name: 'Verde azulado', base: Color(0xFF009E73), tint: Color(0xFFDDEFE9)),
    VoteOptionColor(
        name: 'Bermellón', base: Color(0xFFD55E00), tint: Color(0xFFF6E7DB)),
    VoteOptionColor(
        name: 'Púrpura rosado', base: Color(0xFFCC79A7), tint: Color(0xFFF5EBEF)),
    VoteOptionColor(
        name: 'Celeste', base: Color(0xFF56B4E9), tint: Color(0xFFE7F2F7)),
    VoteOptionColor(
        name: 'Naranja', base: Color(0xFFC77400), tint: Color(0xFFF5EADB)),
    VoteOptionColor(
        name: 'Oliva', base: Color(0xFFA69B00), tint: Color(0xFFF1EFDB)),
    VoteOptionColor(
        name: 'Gris', base: Color(0xFF8A8A8A), tint: Color(0xFFEDEDEC)),
  ];

  /// Resolves a stored ARGB value back to its palette entry. Falls back to grey
  /// so an election configured before a palette change never renders broken.
  static VoteOptionColor fromBase(int argb) => voteOptionPalette.firstWhere(
        (option) => option.base.toARGB32() == argb,
        orElse: () => voteOptionPalette.last,
      );
}

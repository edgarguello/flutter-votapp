import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The spacing scale. Nothing outside this set may be used for layout gaps or
/// padding — an off-scale number in a widget is a bug.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;

  /// Off-scale, component-level gap between an inline icon and its label.
  /// The design uses 6 here; it is named rather than added to the scale so it
  /// stays a component decision and does not become a general step.
  static const iconGap = 6.0;
}

abstract final class AppRadius {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const pill = 999.0;

  static const xsBorder = BorderRadius.all(Radius.circular(xs));
  static const smBorder = BorderRadius.all(Radius.circular(sm));
  static const mdBorder = BorderRadius.all(Radius.circular(md));
  static const pillBorder = BorderRadius.all(Radius.circular(pill));
}

abstract final class AppElevation {
  static const level1 = <BoxShadow>[
    BoxShadow(
      color: Color(0x291C1B1A),
      offset: Offset(0, 1),
      blurRadius: 2,
    ),
    BoxShadow(
      color: Color(0x141C1B1A),
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 1,
    ),
  ];

  static const level2 = <BoxShadow>[
    BoxShadow(
      color: Color(0x331C1B1A),
      offset: Offset(0, 1),
      blurRadius: 2,
    ),
    BoxShadow(
      color: Color(0x1A1C1B1A),
      offset: Offset(0, 2),
      blurRadius: 6,
      spreadRadius: 2,
    ),
  ];
}

/// Fixed measurements the voter table depends on.
abstract final class AppSizing {
  static const tableRowHeight = 44.0;

  // The design specified 44 / 64, sized for short option names like "TVNF".
  // The default names ("Movimiento A") wrap to two lines at the default column
  // width, so the header needs the room; a user who widens the column gets the
  // label on one line and the extra height simply goes unused.
  static const tableHeaderHeightNoCounts = 56.0;
  static const tableHeaderHeightWithCounts = 76.0;

  /// Column resizing. Narrower than the minimum makes a column unreadable;
  /// wider than the maximum starts pushing everything else off screen.
  static const minColumnWidth = 48.0;
  static const maxColumnWidth = 420.0;
  static const columnResizeHandleWidth = 10.0;

  static const topAppBarPaddingV = 14.0;
  static const cardMaxWidth = 1440.0;
  static const tableScrollMaxHeight = 620.0;

  static const avatarDiameter = 34.0;
  static const voteRadioSize = 20.0;
  static const voteOptionColumnWidth = 56.0;

  // Identity block — sticky against horizontal scroll.
  static const colNumber = 40.0;
  static const colCedula = 90.0;
  static const colApellido = 130.0;
  static const colNombre = 120.0;

  // Trailing block — scrolls horizontally.
  static const colTelefono = 110.0;
  static const colACargo = 150.0;
  static const colObs = 150.0;
  static const colCarrera = 90.0;
  static const colFilial = 120.0;
  static const colGrupo = 140.0;
  static const colActualizado = 120.0;

  /// Separates the sticky block from the scrolling one.
  static const stickyDividerWidth = 2.0;
  static const stickyDividerColor = AppColors.outline;

  /// Focus ring. Required on every interactive element: marking a voter without
  /// leaving the keyboard is a hard requirement.
  static const focusRingWidth = 2.0;
  static const focusRingOffset = 2.0;
}

abstract final class AppBreakpoints {
  static const tablet = 1024.0;
  static const desktop = 1440.0;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;
}

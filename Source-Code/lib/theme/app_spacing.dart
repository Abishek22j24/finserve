import 'package:material_ui/material_ui.dart';

/// Consistent spacing and radius tokens used across the finserve UI.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;

  static const EdgeInsets pagePadding = EdgeInsets.all(lg);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: 14,
  );

  static EdgeInsets pagePaddingFor(double width) => EdgeInsets.symmetric(
    horizontal: width < 360
        ? md
        : width < 600
        ? 20
        : lg,
    vertical: lg,
  );
}

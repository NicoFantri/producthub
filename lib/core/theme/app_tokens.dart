import 'package:flutter/material.dart';

abstract final class AppColors {
  // Warm alabaster & organic surface palette inspired by modern editorial catalogs
  static const Color canvas = Color(0xFFF7F8F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF0F2EC);
  static const Color skeletonHighlight = Color(0xFFE5E8DF);

  static const Color border = Color(0xFFE6EAE0);
  static const Color borderStrong = Color(0xFFD0D6C7);

  static const Color textPrimary = Color(0xFF151914);
  static const Color textSecondary = Color(0xFF535B4F);
  static const Color textMuted = Color(0xFF7B8376);

  // Botanical olive-lime accent paired with high-contrast charcoal ink
  static const Color primary = Color(0xFF88BD3C);
  static const Color primaryDark = Color(0xFF5E8A20);
  static const Color primarySoft = Color(0xFFECF4DE);
  static const Color inkSurface = Color(0xFF171B15);

  static const Color success = Color(0xFF3E7B1C);
  static const Color successSoft = Color(0xFFE8F3DC);

  static const Color warning = Color(0xFFD98218);
  static const Color warningSoft = Color(0xFFFEF3DF);

  static const Color danger = Color(0xFFD14343);
  static const Color dangerSoft = Color(0xFFFDECEC);

  static const Color shadow = Color(0x0D151914);
}

abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double full = 999;

  static final BorderRadius card = BorderRadius.circular(md);
  static final BorderRadius gallery = BorderRadius.circular(lg);
  static final BorderRadius control = BorderRadius.circular(sm);
  static final BorderRadius badge = BorderRadius.circular(xs);
  static final BorderRadius pill = BorderRadius.circular(full);
}

abstract final class AppIconSize {
  static const double xs = 14;
  static const double sm = 18;
  static const double md = 20;
  static const double lg = 24;
  static const double empty = 44;
}

abstract final class AppElevation {
  static const double none = 0;
  static const double subtle = 1;
}

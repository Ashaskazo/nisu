import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Matches the responsive breakpoints in store.css, editorial.css, and store-header.css.
abstract final class Breakpoints {
  static const double tiny = 360;
  static const double narrow = 450;
  static const double mobile = 580;
  static const double sliderMobile = 600;
  static const double bulkMobile = 700;
  static const double accountMobile = 760;
  static const double tablet = 800;
  static const double footerDesktop = 900;
  static const double accountTablet = 1000;
  static const double navCollapse = 1100;
  static const double wideDesktop = 1500;
  static const double maxShellWidth = 1600;
  static const double footerMaxWidth = 1320;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isMobile => screenWidth <= Breakpoints.mobile;
  bool get isTablet =>
      screenWidth > Breakpoints.mobile && screenWidth <= Breakpoints.tablet;
  bool get isNavCollapsed => screenWidth <= Breakpoints.navCollapse;
  bool get isFooterDesktop => screenWidth >= Breakpoints.footerDesktop;

  /// Mirrors `.shell` horizontal padding: 6% desktop/mobile, 4% at <=1100px, 80px at >=1500px.
  double get shellHorizontalPadding {
    final w = screenWidth;
    if (w >= Breakpoints.wideDesktop) return 80;
    if (w <= Breakpoints.mobile) return w * 0.06;
    if (w <= Breakpoints.navCollapse) return w * 0.04;
    return w * 0.06;
  }

  /// Mirrors CSS `clamp(min, vwPercent * vw, max)`.
  double clampFluid(double min, double vwFactor, double max) {
    return math.min(max, math.max(min, screenWidth * vwFactor));
  }
}

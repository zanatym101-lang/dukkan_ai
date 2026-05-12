import 'package:flutter/material.dart';

import '../../shared/presentation/layout/responsive_breakpoints.dart';

extension BuildContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  ResponsiveBreakpoint get breakpoint {
    final width = MediaQuery.sizeOf(this).width;
    return ResponsiveBreakpoint.fromWidth(width);
  }
}

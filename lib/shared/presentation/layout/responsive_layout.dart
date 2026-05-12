import 'package:flutter/material.dart';

import 'responsive_breakpoints.dart';

typedef AdaptiveWidgetBuilder =
    Widget Function(BuildContext context, ResponsiveBreakpoint breakpoint);

class AdaptiveLayoutBuilder extends StatelessWidget {
  const AdaptiveLayoutBuilder({required this.builder, super.key});

  final AdaptiveWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final breakpoint = ResponsiveBreakpoint.fromWidth(constraints.maxWidth);
        return builder(context, breakpoint);
      },
    );
  }
}

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    required this.mobile,
    required this.tablet,
    required this.desktop,
    Widget? wide,
    super.key,
  }) : wide = wide ?? desktop;

  final Widget mobile;
  final Widget tablet;
  final Widget desktop;
  final Widget wide;

  @override
  Widget build(BuildContext context) {
    return AdaptiveLayoutBuilder(
      builder: (context, breakpoint) {
        return switch (breakpoint) {
          ResponsiveBreakpoint.mobile => mobile,
          ResponsiveBreakpoint.tablet => tablet,
          ResponsiveBreakpoint.desktop => desktop,
          ResponsiveBreakpoint.wide => wide,
        };
      },
    );
  }
}

extension ResponsiveContext on BuildContext {
  ResponsiveBreakpoint get responsiveBreakpoint {
    return ResponsiveBreakpoint.fromWidth(MediaQuery.sizeOf(this).width);
  }

  bool get isMobileLayout => responsiveBreakpoint.isMobile;
  bool get usesSidebarLayout => responsiveBreakpoint.usesSidebar;
}

import '../../../design_system/foundations/app_breakpoints.dart';

enum ResponsiveBreakpoint {
  mobile,
  tablet,
  desktop,
  wide;

  static ResponsiveBreakpoint fromWidth(double width) {
    if (width >= AppBreakpoints.wideMin) {
      return ResponsiveBreakpoint.wide;
    }
    if (width >= AppBreakpoints.desktopMin) {
      return ResponsiveBreakpoint.desktop;
    }
    if (width >= AppBreakpoints.tabletMin) {
      return ResponsiveBreakpoint.tablet;
    }
    return ResponsiveBreakpoint.mobile;
  }

  bool get isMobile => this == ResponsiveBreakpoint.mobile;
  bool get isTablet => this == ResponsiveBreakpoint.tablet;
  bool get isDesktop => this == ResponsiveBreakpoint.desktop;
  bool get isWide => this == ResponsiveBreakpoint.wide;
  bool get usesSidebar => isDesktop || isWide;
}

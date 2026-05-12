import 'package:flutter/material.dart';

final class AppColors {
  const AppColors._();

  static const ink = Color(0xFF171A1F);
  static const inkMuted = Color(0xFF5C6572);
  static const canvas = Color(0xFFF7F8FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF0F2F5);
  static const border = Color(0xFFE1E5EA);

  static const primary = Color(0xFF006C5B);
  static const primarySoft = Color(0xFFE5F5F1);
  static const secondary = Color(0xFF3346A8);
  static const accent = Color(0xFFB25D14);
  static const success = Color(0xFF17803D);
  static const successSoft = Color(0xFFE8F6ED);
  static const warning = Color(0xFFB7791F);
  static const warningSoft = Color(0xFFFFF4DE);
  static const danger = Color(0xFFBA1A1A);
  static const dangerSoft = Color(0xFFFFEDEA);

  static const darkInk = Color(0xFFE7EAF0);
  static const darkInkMuted = Color(0xFFAAB2C0);
  static const darkCanvas = Color(0xFF0F1216);
  static const darkSurface = Color(0xFF171B21);
  static const darkSurfaceMuted = Color(0xFF202630);
  static const darkBorder = Color(0xFF2B333F);

  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: primarySoft,
    onPrimaryContainer: Color(0xFF003D32),
    secondary: secondary,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE9ECFF),
    onSecondaryContainer: Color(0xFF0E1A57),
    tertiary: accent,
    onTertiary: Colors.white,
    error: danger,
    onError: Colors.white,
    errorContainer: dangerSoft,
    onErrorContainer: Color(0xFF690005),
    surface: surface,
    onSurface: ink,
    onSurfaceVariant: inkMuted,
    outline: border,
    outlineVariant: surfaceMuted,
    shadow: Color(0x330B1220),
    scrim: Color(0x99000000),
    inverseSurface: darkSurface,
    onInverseSurface: darkInk,
    inversePrimary: Color(0xFF72D8C4),
  );

  static const darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF72D8C4),
    onPrimary: Color(0xFF003D32),
    primaryContainer: Color(0xFF004F42),
    onPrimaryContainer: Color(0xFFB5F2E5),
    secondary: Color(0xFFBFC7FF),
    onSecondary: Color(0xFF18256D),
    secondaryContainer: Color(0xFF26368C),
    onSecondaryContainer: Color(0xFFE8EAFF),
    tertiary: Color(0xFFFFB77A),
    onTertiary: Color(0xFF5E2D00),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: darkSurface,
    onSurface: darkInk,
    onSurfaceVariant: darkInkMuted,
    outline: darkBorder,
    outlineVariant: darkSurfaceMuted,
    shadow: Color(0x66000000),
    scrim: Color(0xCC000000),
    inverseSurface: surface,
    onInverseSurface: ink,
    inversePrimary: primary,
  );
}

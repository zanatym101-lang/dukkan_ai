import 'package:flutter/material.dart';

final class AppTypography {
  const AppTypography._();

  static const _fallback = <String>[
    'Noto Sans Arabic',
    'Segoe UI',
    'Tahoma',
    'Arial',
  ];

  static TextTheme textTheme(ColorScheme colors) {
    final baseColor = colors.onSurface;
    final mutedColor = colors.onSurfaceVariant;

    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.18,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.3,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.35,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        height: 1.4,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.55,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: mutedColor,
        fontFamilyFallback: _fallback,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: baseColor,
        fontFamilyFallback: _fallback,
      ),
    );
  }
}

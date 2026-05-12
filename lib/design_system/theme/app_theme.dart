import 'package:flutter/material.dart';

import '../foundations/app_colors.dart';
import '../foundations/app_radius.dart';
import '../foundations/app_spacing.dart';
import '../foundations/app_typography.dart';
import 'app_theme_extensions.dart';

final class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    return _build(
      colors: AppColors.lightScheme,
      semanticColors: AppSemanticColors.light(),
      surfaceTokens: AppSurfaceTokens.light(),
    );
  }

  static ThemeData dark() {
    return _build(
      colors: AppColors.darkScheme,
      semanticColors: AppSemanticColors.dark(),
      surfaceTokens: AppSurfaceTokens.dark(),
    );
  }

  static ThemeData _build({
    required ColorScheme colors,
    required AppSemanticColors semanticColors,
    required AppSurfaceTokens surfaceTokens,
  }) {
    final textTheme = AppTypography.textTheme(colors);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: surfaceTokens.canvas,
      visualDensity: VisualDensity.standard,
      textTheme: textTheme,
      extensions: [semanticColors, surfaceTokens],
      dividerTheme: DividerThemeData(color: colors.outline, space: 1),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: surfaceTokens.canvas,
        foregroundColor: colors.onSurface,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.outline),
          borderRadius: AppRadius.card,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: colors.surface,
        indicatorColor: colors.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? colors.primary : colors.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primaryContainer,
        selectedIconTheme: IconThemeData(color: colors.primary),
        unselectedIconTheme: IconThemeData(color: colors.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelLarge?.copyWith(
          color: colors.primary,
        ),
        unselectedLabelTextStyle: textTheme.labelLarge?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: colors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: colors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: colors.primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.card,
          borderSide: BorderSide(color: colors.error),
        ),
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(104, 46),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(104, 46),
          side: BorderSide(color: colors.outline),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(44),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../foundations/app_colors.dart';
import '../foundations/app_shadows.dart';

@immutable
final class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
  });

  factory AppSemanticColors.light() {
    return const AppSemanticColors(
      success: AppColors.success,
      onSuccess: Colors.white,
      successContainer: AppColors.successSoft,
      warning: AppColors.warning,
      onWarning: Colors.white,
      warningContainer: AppColors.warningSoft,
      info: AppColors.secondary,
      onInfo: Colors.white,
      infoContainer: Color(0xFFE9ECFF),
    );
  }

  factory AppSemanticColors.dark() {
    return const AppSemanticColors(
      success: Color(0xFF82D99D),
      onSuccess: Color(0xFF003914),
      successContainer: Color(0xFF103F22),
      warning: Color(0xFFF2C06E),
      onWarning: Color(0xFF432900),
      warningContainer: Color(0xFF4F390C),
      info: Color(0xFFBFC7FF),
      onInfo: Color(0xFF18256D),
      infoContainer: Color(0xFF26368C),
    );
  }

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) {
      return this;
    }

    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
    );
  }
}

@immutable
final class AppSurfaceTokens extends ThemeExtension<AppSurfaceTokens> {
  const AppSurfaceTokens({
    required this.canvas,
    required this.surfaceMuted,
    required this.cardShadow,
  });

  factory AppSurfaceTokens.light() {
    return const AppSurfaceTokens(
      canvas: AppColors.canvas,
      surfaceMuted: AppColors.surfaceMuted,
      cardShadow: AppShadows.card,
    );
  }

  factory AppSurfaceTokens.dark() {
    return const AppSurfaceTokens(
      canvas: AppColors.darkCanvas,
      surfaceMuted: AppColors.darkSurfaceMuted,
      cardShadow: [],
    );
  }

  final Color canvas;
  final Color surfaceMuted;
  final List<BoxShadow> cardShadow;

  @override
  AppSurfaceTokens copyWith({
    Color? canvas,
    Color? surfaceMuted,
    List<BoxShadow>? cardShadow,
  }) {
    return AppSurfaceTokens(
      canvas: canvas ?? this.canvas,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  AppSurfaceTokens lerp(ThemeExtension<AppSurfaceTokens>? other, double t) {
    if (other is! AppSurfaceTokens) {
      return this;
    }

    return AppSurfaceTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
    );
  }
}

extension AppThemeExtensionLookup on ThemeData {
  AppSemanticColors get semanticColors => extension<AppSemanticColors>()!;
  AppSurfaceTokens get surfaces => extension<AppSurfaceTokens>()!;
}

import 'package:flutter/material.dart';

import '../foundations/app_radius.dart';
import '../foundations/app_spacing.dart';
import '../theme/app_theme_extensions.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.selected = false,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final surfaceTokens = theme.surfaces;

    final decoration = BoxDecoration(
      color: colors.surface,
      borderRadius: AppRadius.card,
      border: Border.all(
        color: selected ? colors.primary : colors.outline,
        width: selected ? 1.4 : 1,
      ),
      boxShadow: surfaceTokens.cardShadow,
    );

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: padding,
      decoration: decoration,
      child: child,
    );

    if (onTap == null) {
      return content;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: onTap,
        child: content,
      ),
    );
  }
}

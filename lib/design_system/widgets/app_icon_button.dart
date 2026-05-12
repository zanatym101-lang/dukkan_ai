import 'package:flutter/material.dart';

import '../foundations/app_radius.dart';

enum AppIconButtonVariant { plain, tonal, outline, danger }

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = AppIconButtonVariant.plain,
    this.isLoading = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = switch (variant) {
      AppIconButtonVariant.plain => IconButton.styleFrom(),
      AppIconButtonVariant.tonal => IconButton.styleFrom(
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.primary,
      ),
      AppIconButtonVariant.outline => IconButton.styleFrom(
        side: BorderSide(color: colors.outline),
      ),
      AppIconButtonVariant.danger => IconButton.styleFrom(
        backgroundColor: colors.errorContainer,
        foregroundColor: colors.error,
      ),
    };

    return Tooltip(
      message: tooltip,
      child: IconButton(
        style: style.copyWith(
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.card),
          ),
        ),
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../design_system/foundations/app_icons.dart';
import '../../../design_system/foundations/app_spacing.dart';
import '../../../design_system/widgets/app_button.dart';

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    required this.title,
    this.message,
    this.onRetry,
    super.key,
  });

  final String title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.error,
              size: 44,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                message!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'إعادة المحاولة',
                icon: AppIcons.retry,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

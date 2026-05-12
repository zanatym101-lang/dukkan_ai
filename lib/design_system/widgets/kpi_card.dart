import 'package:flutter/material.dart';

import '../foundations/app_spacing.dart';
import 'app_card.dart';

enum KpiTrend { neutral, success, warning, danger }

class KpiCard extends StatelessWidget {
  const KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    this.caption,
    this.trend = KpiTrend.neutral,
    super.key,
  });

  final String title;
  final String value;
  final IconData icon;
  final String? caption;
  final KpiTrend trend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = switch (trend) {
      KpiTrend.neutral => colors.primary,
      KpiTrend.success => const Color(0xFF17803D),
      KpiTrend.warning => const Color(0xFFB7791F),
      KpiTrend.danger => colors.error,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: accent, size: 21),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(value, style: theme.textTheme.headlineSmall),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(caption!, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

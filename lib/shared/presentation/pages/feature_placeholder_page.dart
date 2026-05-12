import 'package:flutter/material.dart';

import '../../../design_system/foundations/app_spacing.dart';
import '../../../design_system/widgets/app_card.dart';
import '../widgets/empty_state_view.dart';

class FeaturePlaceholderPage extends StatelessWidget {
  const FeaturePlaceholderPage({
    required this.title,
    required this.icon,
    this.description,
    super.key,
  });

  final String title;
  final IconData icon;
  final String? description;

  @override
  Widget build(BuildContext context) {
    // TODO: Replace this boundary placeholder after product workflows,
    // permissions, and Supabase read models are finalized.
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 360),
              child: EmptyStateView(
                title: title,
                message:
                    description ??
                    'هذه الوحدة جاهزة للتصميم والربط في المرحلة التالية.',
                icon: icon,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

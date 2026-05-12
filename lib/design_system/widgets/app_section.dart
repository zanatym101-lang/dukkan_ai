import 'package:flutter/material.dart';

import '../foundations/app_spacing.dart';
import 'section_header.dart';

class AppSection extends StatelessWidget {
  const AppSection({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title, subtitle: subtitle, trailing: trailing),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}

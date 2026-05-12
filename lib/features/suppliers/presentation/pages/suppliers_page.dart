import 'package:flutter/material.dart';

import '../../../../routing/app_routes.dart';
import '../../../../shared/presentation/pages/feature_placeholder_page.dart';

class SuppliersPage extends StatelessWidget {
  const SuppliersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholderPage(
      title: AppRoute.suppliers.title,
      icon: AppRoute.suppliers.icon,
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../routing/app_routes.dart';
import '../../../../shared/presentation/pages/feature_placeholder_page.dart';

class PurchasesPage extends StatelessWidget {
  const PurchasesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholderPage(
      title: AppRoute.purchases.title,
      icon: AppRoute.purchases.icon,
    );
  }
}

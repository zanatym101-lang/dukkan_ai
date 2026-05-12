import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design_system/foundations/app_spacing.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/app_section.dart';
import '../../providers/settings_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref
        .watch(themeModeProvider)
        .when(
          data: (mode) => mode,
          error: (_, _) => ThemeMode.system,
          loading: () => ThemeMode.system,
        );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Text(
            'الإعدادات',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: AppSection(
            title: 'تفضيلات المستخدم',
            child: AppCard(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('المظهر'),
                    subtitle: const Text(
                      'اختر الوضع المناسب للجهاز أو بيئة العمل.',
                    ),
                    trailing: DropdownButton<ThemeMode>(
                      value: themeMode,
                      items: const [
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text('النظام'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text('فاتح'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text('داكن'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(value);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        const SliverToBoxAdapter(child: _SettingsSections()),
      ],
    );
  }
}

class _SettingsSections extends StatelessWidget {
  const _SettingsSections();

  @override
  Widget build(BuildContext context) {
    return const AppSection(
      title: 'إعدادات التشغيل',
      subtitle: 'أساسات جاهزة للمرحلة التالية.',
      child: AppCard(
        child: Column(
          children: [
            ListTile(
              title: Text('إعدادات المتجر'),
              subtitle: Text('الاسم، العملة، الدولة'),
            ),
            ListTile(
              title: Text('إعدادات نقطة البيع'),
              subtitle: Text('الخصومات، الباركود، الإيصالات'),
            ),
            ListTile(
              title: Text('إعدادات المخزون'),
              subtitle: Text('حدود الطلب والتسويات'),
            ),
            ListTile(
              title: Text('إعدادات الإيصال'),
              subtitle: Text('قالب حراري وتصدير PDF'),
            ),
          ],
        ),
      ),
    );
  }
}

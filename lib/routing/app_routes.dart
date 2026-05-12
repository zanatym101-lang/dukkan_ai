import 'package:flutter/material.dart';

import '../design_system/foundations/app_icons.dart';

enum AppRoute {
  auth('/auth', 'تسجيل الدخول', AppIcons.auth, protected: false),
  onboarding('/onboarding', 'إعداد المتجر', AppIcons.store),
  dashboard('/', 'لوحة التحكم', AppIcons.dashboard),
  pos('/pos', 'نقطة البيع', AppIcons.pos),
  inventory('/inventory', 'المخزون', AppIcons.inventory),
  treasury('/treasury', 'الخزينة', AppIcons.treasury),
  purchases('/purchases', 'المشتريات', AppIcons.purchases),
  suppliers('/suppliers', 'الموردون', AppIcons.suppliers),
  aiAssistant('/ai-assistant', 'مساعد الذكاء الاصطناعي', AppIcons.aiAssistant),
  settings('/settings', 'الإعدادات', AppIcons.settings);

  const AppRoute(this.path, this.title, this.icon, {this.protected = true});

  final String path;
  final String title;
  final IconData icon;
  final bool protected;
}

const mainNavigationRoutes = <AppRoute>[
  AppRoute.dashboard,
  AppRoute.pos,
  AppRoute.inventory,
  AppRoute.treasury,
  AppRoute.purchases,
  AppRoute.suppliers,
  AppRoute.aiAssistant,
  AppRoute.settings,
];

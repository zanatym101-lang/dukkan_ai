import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/ai_assistant/presentation/pages/ai_assistant_page.dart';
import '../features/auth/presentation/pages/auth_page.dart';
import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/inventory/presentation/pages/inventory_page.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/pos/presentation/pages/pos_page.dart';
import '../features/purchases/presentation/pages/purchases_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/suppliers/presentation/pages/suppliers_page.dart';
import '../features/treasury/presentation/pages/treasury_page.dart';
import '../services/supabase/supabase_auth_service.dart';
import '../services/supabase/supabase_service.dart';
import '../shared/presentation/layout/app_scaffold.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final supabaseService = ref.watch(supabaseServiceProvider);
  final authService = ref.watch(supabaseAuthServiceProvider);

  return GoRouter(
    initialLocation: AppRoute.dashboard.path,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final location = state.uri.path;
      final isAuthRoute = location == AppRoute.auth.path;
      final isOnboardingRoute = location == AppRoute.onboarding.path;
      final requiresAuth = _requiresAuth(location);

      if (!supabaseService.isConfigured) {
        return null;
      }

      final isAuthenticated = authService.currentUser != null;
      if ((requiresAuth || isOnboardingRoute) && !isAuthenticated) {
        return AppRoute.auth.path;
      }
      if (isAuthRoute && isAuthenticated) {
        return AppRoute.dashboard.path;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoute.auth.path,
        name: AppRoute.auth.name,
        builder: (context, state) => const AuthPage(),
      ),
      GoRoute(
        path: AppRoute.onboarding.path,
        name: AppRoute.onboarding.name,
        builder: (context, state) => const OnboardingPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoute.dashboard.path,
            name: AppRoute.dashboard.name,
            builder: (context, state) => const DashboardPage(),
            routes: [
              GoRoute(
                path: 'activity',
                name: 'dashboardActivity',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoute.pos.path,
            name: AppRoute.pos.name,
            builder: (context, state) => const PosPage(),
          ),
          GoRoute(
            path: AppRoute.inventory.path,
            name: AppRoute.inventory.name,
            builder: (context, state) => const InventoryPage(),
          ),
          GoRoute(
            path: AppRoute.treasury.path,
            name: AppRoute.treasury.name,
            builder: (context, state) => const TreasuryPage(),
          ),
          GoRoute(
            path: AppRoute.purchases.path,
            name: AppRoute.purchases.name,
            builder: (context, state) => const PurchasesPage(),
          ),
          GoRoute(
            path: AppRoute.suppliers.path,
            name: AppRoute.suppliers.name,
            builder: (context, state) => const SuppliersPage(),
          ),
          GoRoute(
            path: AppRoute.aiAssistant.path,
            name: AppRoute.aiAssistant.name,
            builder: (context, state) => const AiAssistantPage(),
          ),
          GoRoute(
            path: AppRoute.settings.path,
            name: AppRoute.settings.name,
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
    ],
  );
});

bool _requiresAuth(String location) {
  return mainNavigationRoutes.any((route) {
    if (route.path == '/') {
      return location == '/';
    }

    return location == route.path || location.startsWith('${route.path}/');
  });
}

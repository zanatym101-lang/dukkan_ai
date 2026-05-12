import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../design_system/foundations/app_icons.dart';
import '../../../design_system/foundations/app_radius.dart';
import '../../../design_system/foundations/app_spacing.dart';
import '../../../design_system/theme/app_theme_extensions.dart';
import '../../../design_system/widgets/app_bottom_sheet.dart';
import '../../../design_system/widgets/app_card.dart';
import '../../../design_system/widgets/app_icon_button.dart';
import '../../../features/stores/domain/entities/store_entity.dart';
import '../../../features/stores/providers/store_context_providers.dart';
import '../../../offline/services/sync_status_provider.dart';
import '../../../routing/app_routes.dart';
import '../../../services/supabase/supabase_auth_service.dart';
import 'responsive_breakpoints.dart';
import 'shell_metrics.dart';

class AppScaffold extends ConsumerWidget {
  const AppScaffold({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPath = GoRouterState.of(context).uri.path;
    final selectedRoute = _selectedRouteFor(currentPath);

    return LayoutBuilder(
      builder: (context, constraints) {
        final breakpoint = ResponsiveBreakpoint.fromWidth(constraints.maxWidth);
        final shell = _ShellFrame(
          selectedRoute: selectedRoute,
          breakpoint: breakpoint,
          child: child,
        );

        if (breakpoint.isMobile) {
          return Scaffold(
            appBar: _TopAppBar(selectedRoute: selectedRoute, compact: true),
            body: shell,
            bottomNavigationBar: _MobileBottomNavigation(
              selectedRoute: selectedRoute,
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              if (breakpoint.usesSidebar)
                _DesktopSidebar(selectedRoute: selectedRoute)
              else
                _TabletRail(selectedRoute: selectedRoute),
              Expanded(
                child: Column(
                  children: [
                    _TopAppBar(selectedRoute: selectedRoute),
                    Expanded(child: shell),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShellFrame extends StatelessWidget {
  const _ShellFrame({
    required this.selectedRoute,
    required this.child,
    required this.breakpoint,
  });

  final AppRoute selectedRoute;
  final Widget child;
  final ResponsiveBreakpoint breakpoint;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = switch (breakpoint) {
      ResponsiveBreakpoint.mobile => AppSpacing.md,
      ResponsiveBreakpoint.tablet => AppSpacing.lg,
      ResponsiveBreakpoint.desktop => AppSpacing.xl,
      ResponsiveBreakpoint.wide => AppSpacing.xl,
    };

    return ColoredBox(
      color: Theme.of(context).surfaces.canvas,
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ShellMetrics.pageMaxWidth,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                AppSpacing.md,
                horizontalPadding,
                AppSpacing.xl,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _TopAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const _TopAppBar({required this.selectedRoute, this.compact = false});

  final AppRoute selectedRoute;
  final bool compact;

  @override
  Size get preferredSize => const Size.fromHeight(ShellMetrics.topBarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final currentStore = ref.watch(currentStoreProvider);

    return Container(
      height: ShellMetrics.topBarHeight,
      decoration: BoxDecoration(
        color: Theme.of(context).surfaces.canvas,
        border: Border(bottom: BorderSide(color: colors.outline)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.md : AppSpacing.lg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              selectedRoute.title,
              style: Theme.of(context).textTheme.titleLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (!compact) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: _StoreSwitcher(currentStore: currentStore),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          _SyncIndicator(compact: compact),
          const SizedBox(width: AppSpacing.xs),
          AppIconButton(
            icon: AppIcons.notifications,
            tooltip: 'الإشعارات',
            variant: AppIconButtonVariant.outline,
            onPressed: () {
              // TODO: Open notification center when alerts are connected.
            },
          ),
          const SizedBox(width: AppSpacing.xs),
          AppIconButton(
            icon: AppIcons.profile,
            tooltip: 'حساب المستخدم',
            variant: AppIconButtonVariant.outline,
            onPressed: () async {
              await ref.read(supabaseAuthServiceProvider).signOut();
              if (context.mounted) {
                context.go(AppRoute.auth.path);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _SyncIndicator extends ConsumerWidget {
  const _SyncIndicator({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncStatusProvider);
    return status.when(
      data: (value) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: value.isOnline
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          compact
              ? (value.isOnline ? 'متصل' : 'بدون اتصال')
              : '${value.isOnline ? 'متصل' : 'بدون اتصال'} · ${value.pendingOperations}',
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ),
      error: (error, stackTrace) => const SizedBox.shrink(),
      loading: () => const SizedBox.shrink(),
    );
  }
}

class _StoreSwitcher extends StatelessWidget {
  const _StoreSwitcher({required this.currentStore});

  final AsyncValue<StoreEntity?> currentStore;

  @override
  Widget build(BuildContext context) {
    final label = currentStore.when(
      data: (store) => store?.name ?? 'اختر المتجر',
      error: (error, stackTrace) => 'تعذر تحميل المتجر',
      loading: () => 'جار تحميل المتجر',
    );

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      onTap: () {
        // TODO: Replace with store switcher menu after onboarding exists.
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.store, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(AppIcons.chevronDown, size: 20),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({required this.selectedRoute});

  final AppRoute selectedRoute;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: ShellMetrics.sidebarExpandedWidth,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(left: BorderSide(color: colors.outline)),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _BrandMark(),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: ListView.separated(
              itemBuilder: (context, index) {
                final route = mainNavigationRoutes[index];
                return _SidebarDestination(
                  route: route,
                  selected: route == selectedRoute,
                );
              },
              separatorBuilder: (context, index) => const SizedBox(height: 4),
              itemCount: mainNavigationRoutes.length,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabletRail extends StatelessWidget {
  const _TabletRail({required this.selectedRoute});

  final AppRoute selectedRoute;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = mainNavigationRoutes.indexOf(selectedRoute);

    return NavigationRail(
      selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
      minWidth: ShellMetrics.sidebarCollapsedWidth,
      destinations: [
        for (final route in mainNavigationRoutes)
          NavigationRailDestination(
            icon: Icon(route.icon),
            label: Text(route.title),
          ),
      ],
      onDestinationSelected: (index) {
        context.go(mainNavigationRoutes[index].path);
      },
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: AppRadius.card,
          ),
          child: Icon(AppIcons.store, color: colors.primary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dukkan AI', style: Theme.of(context).textTheme.titleMedium),
              Text('ERP Lite', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _SidebarDestination extends StatelessWidget {
  const _SidebarDestination({required this.route, required this.selected});

  final AppRoute route;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: AppRadius.card,
      onTap: () => context.go(route.path),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? colors.primaryContainer : Colors.transparent,
          borderRadius: AppRadius.card,
        ),
        child: Row(
          children: [
            Icon(
              route.icon,
              size: 21,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                route.title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileBottomNavigation extends StatelessWidget {
  const _MobileBottomNavigation({required this.selectedRoute});

  final AppRoute selectedRoute;

  static const _primaryMobileRoutes = <AppRoute>[
    AppRoute.dashboard,
    AppRoute.pos,
    AppRoute.inventory,
    AppRoute.treasury,
  ];

  static const _moreRoutes = <AppRoute>[
    AppRoute.purchases,
    AppRoute.suppliers,
    AppRoute.aiAssistant,
    AppRoute.settings,
  ];

  @override
  Widget build(BuildContext context) {
    final isMoreSelected = _moreRoutes.contains(selectedRoute);
    final selectedIndex = isMoreSelected
        ? _primaryMobileRoutes.length
        : _primaryMobileRoutes.indexOf(selectedRoute);

    return NavigationBar(
      selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
      destinations: [
        for (final route in _primaryMobileRoutes)
          NavigationDestination(icon: Icon(route.icon), label: route.title),
        const NavigationDestination(
          icon: Icon(Icons.more_horiz),
          label: 'المزيد',
        ),
      ],
      onDestinationSelected: (index) {
        if (index < _primaryMobileRoutes.length) {
          context.go(_primaryMobileRoutes[index].path);
          return;
        }

        AppBottomSheet.show<void>(
          context: context,
          title: 'المزيد',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final route in _moreRoutes)
                ListTile(
                  leading: Icon(route.icon),
                  title: Text(route.title),
                  selected: selectedRoute == route,
                  onTap: () {
                    Navigator.of(context).pop();
                    context.go(route.path);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

AppRoute _selectedRouteFor(String currentPath) {
  return mainNavigationRoutes.firstWhere((route) {
    if (route.path == '/') {
      return currentPath == '/';
    }

    return currentPath == route.path ||
        currentPath.startsWith('${route.path}/');
  }, orElse: () => AppRoute.dashboard);
}

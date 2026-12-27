import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_role.dart';
import '../constants/breakpoints.dart';
import '../router/app_routes.dart';
import '../router/nav_destinations.dart';
import '../session/session.dart';
import 'unread_badge.dart';

/// Rol bazlı alt menü + app bar iskeleti – docs/05 §3, §4, §5.1.
/// < 840dp: alt NavigationBar, ≥ 840dp: sol NavigationRail.
class AppScaffold extends ConsumerWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.showNavigation = true,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  /// Alt seviye ekranlarda (detay, form) menü gizlenir.
  final bool showNavigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final destinations = showNavigation ? destinationsFor(session.role) : const <NavDestination>[];
    final location = GoRouterState.of(context).uri.path;
    final selected = selectedIndexFor(destinations, location);

    final appBar = AppBar(
      title: Text(title),
      actions: [
        ...?actions,
        if (session.role == AppRole.guest)
          TextButton(onPressed: () => context.go(AppRoutes.login), child: const Text('Giriş Yap'))
        else if (location != AppRoutes.settings)
          IconButton(
            tooltip: 'Ayarlar',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
      ],
    );

    if (destinations.isEmpty) {
      return Scaffold(appBar: appBar, body: body, floatingActionButton: floatingActionButton);
    }

    void onSelect(int i) => context.go(destinations[i].route);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (Breakpoints.isExpanded(constraints.maxWidth)) {
          return Scaffold(
            appBar: appBar,
            floatingActionButton: floatingActionButton,
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: selected,
                  onDestinationSelected: onSelect,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: _iconOf(d, d.icon),
                        selectedIcon: _iconOf(d, d.selectedIcon),
                        label: Text(d.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: appBar,
          body: body,
          floatingActionButton: floatingActionButton,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selected ?? 0,
            onDestinationSelected: onSelect,
            destinations: [
              for (final d in destinations)
                NavigationDestination(
                  icon: _iconOf(d, d.icon),
                  selectedIcon: _iconOf(d, d.selectedIcon),
                  label: d.label,
                ),
            ],
          ),
        );
      },
    );
  }

  /// Bildirimler sekmesinde okunmamış sayısı da görünür (FR-NOT-06).
  static Widget _iconOf(NavDestination destination, IconData icon) =>
      destination.route == AppRoutes.notifications ? UnreadBadge(child: Icon(icon)) : Icon(icon);
}

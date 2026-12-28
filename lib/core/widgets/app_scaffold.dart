import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_role.dart';
import '../constants/app_spacing.dart';
import '../constants/breakpoints.dart';
import '../router/app_routes.dart';
import '../router/nav_destinations.dart';
import '../services/permission_service.dart';
import '../session/session.dart';
import '../theme/brand_colors.dart';
import 'app_logo.dart';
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
    this.isHome = false,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  /// Alt seviye ekranlarda (detay, form) menü gizlenir.
  final bool showNavigation;

  /// Ana sayfada başlık yerine mavi zemin üzerinde logo ve uygulama adı görünür.
  final bool isHome;

  /// Alt menüsü olmayan kaydırılan sayfaların boşluğu; son satır telefonun gezinme çubuğunun altında kalmaz.
  static EdgeInsets pagePaddingOf(BuildContext context) =>
      EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.screen, AppSpacing.screen,
          AppSpacing.screen + MediaQuery.paddingOf(context).bottom);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final permissions = ref.watch(permissionServiceProvider);
    // Yetkisi kaldırılmış sayfanın sekmesi görünmez (ROLE-R2).
    final permitted = [
      if (showNavigation)
        for (final destination in destinationsFor(session.role))
          if (permissionFor(destination.route) case final permission
              when permission == null || permissions.can(permission))
            destination,
    ];
    final destinations = permitted.length < 2 ? const <NavDestination>[] : permitted; // menü en az iki sekme ister
    final location = GoRouterState.of(context).uri.path;
    final selected = selectedIndexFor(destinations, location);

    final brand = Theme.of(context).extension<BrandColors>()!;
    final appBar = AppBar(
      backgroundColor: isHome ? brand.headerStart : null,
      foregroundColor: isHome ? brand.onHeader : null,
      systemOverlayStyle: isHome ? SystemUiOverlayStyle.light : null, // mavi üzerinde beyaz saat ve pil
      title: isHome ? _BrandTitle(color: brand.onHeader) : Text(title),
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
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(color: brand.headerStart.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -4)),
              ],
            ),
            child: NavigationBar(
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
          ),
        );
      },
    );
  }

  /// Bildirimler sekmesinde okunmamış sayısı da görünür (FR-NOT-06).
  static Widget _iconOf(NavDestination destination, IconData icon) =>
      destination.route == AppRoutes.notifications ? UnreadBadge(child: Icon(icon)) : Icon(icon);
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        spacing: AppSpacing.md,
        children: [
          const AppLogo(size: 34),
          Flexible(
            child: Text(
              'InternMeet',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(color: color),
            ),
          ),
        ],
      );
}

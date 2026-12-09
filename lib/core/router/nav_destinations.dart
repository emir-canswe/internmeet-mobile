import 'package:flutter/material.dart';

import '../constants/app_role.dart';
import 'app_routes.dart';

/// Alt menü / NavigationRail sekmesi.
class NavDestination {
  const NavDestination(this.label, this.icon, this.selectedIcon, this.route);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
}

/// Rol bazlı alt menü – docs/05 §5.1. Misafirde menü yoktur.
List<NavDestination> destinationsFor(AppRole role) {
  const home = NavDestination('Ana Sayfa', Icons.home_outlined, Icons.home, AppRoutes.home);
  const notifications =
      NavDestination('Bildirimler', Icons.notifications_outlined, Icons.notifications, AppRoutes.notifications);
  const reports = NavDestination('Raporlar', Icons.bar_chart_outlined, Icons.bar_chart, AppRoutes.reports);
  const approvals =
      NavDestination('Onaylar', Icons.verified_outlined, Icons.verified, AppRoutes.companyApprovals);

  switch (role) {
    case AppRole.student:
      return const [
        home,
        NavDestination('İlanlar', Icons.work_outline, Icons.work, AppRoutes.postings),
        NavDestination('Başvurularım', Icons.assignment_outlined, Icons.assignment, AppRoutes.myApplications),
        notifications,
        NavDestination('Profil', Icons.person_outline, Icons.person, AppRoutes.cvProfile),
      ];
    case AppRole.company:
      return const [
        home,
        NavDestination('İlanlarım', Icons.work_outline, Icons.work, AppRoutes.companyPostings),
        NavDestination('Başvurular', Icons.people_outline, Icons.people, AppRoutes.companyApplications),
        notifications,
        NavDestination('Şirketim', Icons.business_outlined, Icons.business, AppRoutes.companyProfile),
      ];
    case AppRole.careerCenter:
      return const [
        home,
        approvals,
        NavDestination('İlanlar', Icons.work_outline, Icons.work, AppRoutes.postings),
        reports,
        notifications,
      ];
    case AppRole.admin:
      return const [
        home,
        NavDestination('Kullanıcılar', Icons.manage_accounts_outlined, Icons.manage_accounts, AppRoutes.adminUsers),
        approvals,
        reports,
        NavDestination('Yönetim', Icons.admin_panel_settings_outlined, Icons.admin_panel_settings, AppRoutes.adminLookups),
      ];
    case AppRole.guest:
      return const [];
  }
}

/// Mevcut konuma göre seçili sekmenin indeksi (eşleşme yoksa null).
int? selectedIndexFor(List<NavDestination> destinations, String location) {
  int? best;
  var bestLength = 0;
  for (var i = 0; i < destinations.length; i++) {
    final route = destinations[i].route;
    if ((location == route || location.startsWith('$route/')) && route.length > bestLength) {
      best = i;
      bestLength = route.length;
    }
  }
  return best;
}

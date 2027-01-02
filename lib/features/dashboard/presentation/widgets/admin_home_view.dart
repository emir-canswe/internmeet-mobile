import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../report/domain/entities/system_count.dart';
import '../../../report/presentation/providers/report_providers.dart';
import '../../../report/presentation/widgets/system_stat_card.dart';
import 'home_layout.dart';
import 'home_section.dart';
import 'quick_action_tile.dart';

/// Yöneticinin ana sayfası: genel sayılar ve yönetim sayfalarına hızlı erişim.
class AdminHomeView extends ConsumerWidget {
  const AdminHomeView({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HomeLayout(
      user: user,
      onRefresh: () => ref.invalidate(systemCountProvider),
      children: const [
        HomeSection(
          title: 'Genel istatistikler',
          child: StatGrid(cards: [
            SystemStatCard(SystemCount.users),
            SystemStatCard(SystemCount.companies),
            SystemStatCard(SystemCount.publishedPostings),
            SystemStatCard(SystemCount.applications),
          ]),
        ),
        HomeSection(
          title: 'Hızlı erişim',
          child: Column(
            spacing: AppSpacing.md,
            children: [
              QuickActionTile(
                label: 'Kullanıcı yönetimi',
                icon: Icons.manage_accounts_outlined,
                route: AppRoutes.adminUsers,
              ),
              QuickActionTile(
                label: 'Şirket onayları',
                icon: Icons.verified_outlined,
                route: AppRoutes.companyApprovals,
              ),
              QuickActionTile(
                label: 'Tüm başvurular',
                icon: Icons.assignment_outlined,
                route: AppRoutes.allApplications,
                push: true,
              ),
              QuickActionTile(
                label: 'Roller ve yetkiler',
                icon: Icons.admin_panel_settings_outlined,
                route: AppRoutes.adminRoles,
                push: true,
              ),
              QuickActionTile(
                label: 'Sabit veriler',
                icon: Icons.list_alt_outlined,
                route: AppRoutes.adminLookups,
              ),
              QuickActionTile(
                label: 'İşlem kayıtları',
                icon: Icons.history,
                route: AppRoutes.adminAuditLogs,
                push: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

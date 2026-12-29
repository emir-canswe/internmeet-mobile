import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../report/domain/entities/system_count.dart';
import '../../../report/presentation/providers/report_providers.dart';
import '../../../report/presentation/widgets/system_stat_card.dart';
import 'home_layout.dart';
import 'home_section.dart';
import 'quick_action_tile.dart';

/// Kariyer merkezinin ana sayfası: onay bekleyen şirketler, bütün başvurular ve genel sayılar.
class CareerCenterHomeView extends ConsumerWidget {
  const CareerCenterHomeView({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HomeLayout(
      user: user,
      onRefresh: () => ref.invalidate(systemCountProvider),
      children: [
        SystemStatCard(
          SystemCount.pendingCompanies,
          onTap: () => context.go(AppRoutes.companyApprovals),
        ),
        const QuickActionTile(
          label: 'Tüm başvurular',
          icon: Icons.assignment_outlined,
          route: AppRoutes.allApplications,
          push: true,
        ),
        HomeSection(
          title: 'Genel istatistikler',
          onSeeAll: () => context.go(AppRoutes.reports),
          child: const StatGrid(cards: [
            SystemStatCard(SystemCount.students),
            SystemStatCard(SystemCount.companies),
            SystemStatCard(SystemCount.publishedPostings),
            SystemStatCard(SystemCount.applications),
          ]),
        ),
      ],
    );
  }
}

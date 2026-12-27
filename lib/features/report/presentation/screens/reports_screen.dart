import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../widgets/company_report_view.dart';
import '../widgets/student_report_view.dart';
import '../widgets/system_report_view.dart';

/// S22 – Raporlar ve İstatistik. Herkes kendi rolünün raporunu görür (FR-REP-01..04).
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    return AppScaffold(
      title: 'Raporlar',
      // Öğrenci ve şirketin alt menüsünde rapor yoktur; onlara ana sayfanın üstüne açılır.
      showNavigation: user?.role != AppRole.student && user?.role != AppRole.company,
      body: switch (user?.role) {
        AppRole.student => const StudentReportView(),
        AppRole.company => switch (user!.companyId) {
            final companyId? => CompanyReportView(companyId: companyId),
            null => EmptyView(
                message: 'Raporlar için önce şirket bilgilerinizi girin.',
                icon: Icons.business_outlined,
                actionLabel: 'Şirket profiline git',
                onAction: () => context.go(AppRoutes.companyProfile),
              ),
          },
        AppRole.careerCenter || AppRole.admin => const SystemReportView(),
        AppRole.guest || null => const LoadingView(),
      },
    );
  }
}

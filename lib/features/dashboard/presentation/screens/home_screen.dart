import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../widgets/admin_home_view.dart';
import '../widgets/career_center_home_view.dart';
import '../widgets/company_home_view.dart';
import '../widgets/student_home_view.dart';

/// S05 – Ana Sayfa. Rolü kullanıcıdan alır ve o rolün görünümünü gösterir (DASH-R1).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    return AppScaffold(
      title: 'Ana Sayfa',
      isHome: true,
      body: switch (user?.role) {
        AppRole.student => StudentHomeView(user: user!),
        AppRole.company => CompanyHomeView(user: user!),
        AppRole.careerCenter => CareerCenterHomeView(user: user!),
        AppRole.admin => AdminHomeView(user: user!),
        // Misafir bu sayfaya giremez; çıkış yapılırken kısa süre kullanıcı boş kalabilir.
        AppRole.guest || null => const LoadingView(),
      },
    );
  }
}

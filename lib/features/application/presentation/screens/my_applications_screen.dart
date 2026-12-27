import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/application.dart';
import '../../domain/services/application_status_policy.dart';
import '../providers/application_providers.dart';
import '../widgets/application_card.dart';

/// S11 – Başvurularım: Tümü / Devam Eden / Sonuçlanan (FR-APP-03, APP-R2).
class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  static bool _isFinal(Application application) => ApplicationStatusPolicy.isFinal(application.status);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: AppScaffold(
        title: 'Başvurularım',
        actions: [
          IconButton(
            tooltip: 'Mülakatlarım',
            onPressed: () => context.push(AppRoutes.myInterviews),
            icon: const Icon(Icons.event_outlined),
          ),
        ],
        body: AsyncValueView<List<Application>>(
          value: ref.watch(myApplicationsProvider),
          onRetry: () => ref.invalidate(myApplicationsProvider),
          isEmpty: (applications) => applications.isEmpty,
          empty: EmptyView(
            message: 'Henüz başvurunuz yok.',
            icon: Icons.assignment_outlined,
            actionLabel: 'İlanlara göz at',
            onAction: () => context.go(AppRoutes.postings),
          ),
          data: (applications) => Column(
            children: [
              const AppTabBar(labels: ['Tümü', 'Devam Eden', 'Sonuçlanan']),
              Expanded(
                child: TabBarView(
                  children: [
                    _ApplicationList(applications),
                    _ApplicationList(applications.where((item) => !_isFinal(item)).toList()),
                    _ApplicationList(applications.where(_isFinal).toList()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplicationList extends StatelessWidget {
  const _ApplicationList(this.applications);

  final List<Application> applications;

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return const EmptyView(message: 'Bu durumda başvurunuz yok.', icon: Icons.assignment_outlined);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.screen),
      itemCount: applications.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => ApplicationCard.forStudent(
        application: applications[index],
        onTap: () => context.push(AppRoutes.applicationDetailOf(applications[index].id)),
      ),
    );
  }
}

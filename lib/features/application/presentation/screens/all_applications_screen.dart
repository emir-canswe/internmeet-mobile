import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../providers/application_providers.dart';
import '../widgets/application_card.dart';
import '../widgets/application_filter_list.dart';

/// S29 – Kariyer merkezi ve admin bütün başvuruları görür, değiştiremez (FR-CAR-03).
class AllApplicationsScreen extends ConsumerWidget {
  const AllApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: 'Tüm Başvurular',
      showNavigation: false,
      body: ApplicationFilterList(
        value: ref.watch(allApplicationsProvider),
        limit: ref.watch(allApplicationsLimitProvider),
        onShowMore: ref.read(allApplicationsLimitProvider.notifier).showMore,
        onRetry: () => ref.invalidate(allApplicationsProvider),
        cardBuilder: (application) => ApplicationCard.forStaff(
          application: application,
          onTap: () => context.push(AppRoutes.staffApplicationDetailOf(application.id)),
        ),
      ),
    );
  }
}

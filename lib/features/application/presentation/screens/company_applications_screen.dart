import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../posting/presentation/providers/posting_providers.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_status.dart';
import '../providers/application_providers.dart';
import '../widgets/application_card.dart';

/// S18 – Şirkete gelen başvurular; ilana ve duruma göre filtrelenir (FR-APP-05).
class CompanyApplicationsScreen extends ConsumerStatefulWidget {
  const CompanyApplicationsScreen({super.key, this.postingId});

  /// Verilirse liste bu ilanla açılır.
  final String? postingId;

  @override
  ConsumerState<CompanyApplicationsScreen> createState() => _CompanyApplicationsScreenState();
}

class _CompanyApplicationsScreenState extends ConsumerState<CompanyApplicationsScreen> {
  late String? _postingId = widget.postingId;
  ApplicationStatus? _status;

  @override
  Widget build(BuildContext context) {
    final provider = companyApplicationsProvider(_postingId);
    final limit = ref.watch(companyApplicationsLimitProvider(_postingId));
    return AppScaffold(
      title: 'Gelen Başvurular',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, 0),
            child: _postingDropdown(),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                for (final status in [null, ...ApplicationStatus.values])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    child: ChoiceChip(
                      label: Text(status?.displayName ?? 'Tümü'),
                      selected: status == _status,
                      onSelected: (_) => setState(() => _status = status),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncValueView<List<Application>>(
              value: ref.watch(provider),
              keepPreviousData: true,
              onRetry: () => ref.invalidate(provider),
              data: (applications) => _ApplicationList(
                applications: [
                  for (final item in applications)
                    if (_status == null || item.status == _status) item,
                ],
                // Liste sınıra ulaştıysa arkasında başka başvuru olabilir.
                onShowMore: applications.length < limit
                    ? null
                    : ref.read(companyApplicationsLimitProvider(_postingId).notifier).showMore,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _postingDropdown() {
    final postings = ref.watch(myPostingsProvider).value ?? const [];
    // İlanlar yüklenene kadar (ya da ilan silindiyse) seçili ID listede yoktur.
    final selected = postings.any((posting) => posting.id == _postingId) ? _postingId : null;
    return DropdownButtonFormField<String?>(
      key: ValueKey((selected, postings.length)),
      initialValue: selected,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'İlan', prefixIcon: Icon(Icons.work_outline)),
      onChanged: (postingId) => setState(() => _postingId = postingId),
      items: [
        const DropdownMenuItem(value: null, child: Text('Tüm ilanlar')),
        for (final posting in postings)
          DropdownMenuItem(value: posting.id, child: Text(posting.info.title, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

class _ApplicationList extends StatelessWidget {
  const _ApplicationList({required this.applications, required this.onShowMore});

  final List<Application> applications;

  /// null ise başka başvuru yoktur.
  final VoidCallback? onShowMore;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        if (applications.isEmpty)
          const EmptyView(message: 'Bu filtreye uygun başvuru yok.', icon: Icons.people_outline),
        for (final application in applications)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ApplicationCard.forCompany(
              application: application,
              onTap: () => context.push(AppRoutes.applicantDetailOf(application.id)),
            ),
          ),
        if (onShowMore != null)
          TextButton(onPressed: onShowMore, child: const Text('Daha fazla göster')),
      ],
    );
  }
}

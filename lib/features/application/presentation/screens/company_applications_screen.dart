import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../posting/presentation/providers/posting_providers.dart';
import '../providers/application_providers.dart';
import '../widgets/application_card.dart';
import '../widgets/application_filter_list.dart';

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

  @override
  Widget build(BuildContext context) {
    final provider = companyApplicationsProvider(_postingId);
    return AppScaffold(
      title: 'Gelen Başvurular',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, 0),
            child: _postingDropdown(),
          ),
          Expanded(
            child: ApplicationFilterList(
              value: ref.watch(provider),
              limit: ref.watch(companyApplicationsLimitProvider(_postingId)),
              onShowMore: ref.read(companyApplicationsLimitProvider(_postingId).notifier).showMore,
              onRetry: () => ref.invalidate(provider),
              cardBuilder: (application) => ApplicationCard.forCompany(
                application: application,
                onTap: () => context.push(AppRoutes.applicantDetailOf(application.id)),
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

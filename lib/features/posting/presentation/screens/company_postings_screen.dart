import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/permission.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/role_gate.dart';
import '../../../company/domain/entities/company.dart';
import '../../../company/presentation/providers/company_providers.dart';
import '../../domain/entities/posting.dart';
import '../../domain/entities/posting_status.dart';
import '../providers/posting_providers.dart';
import '../widgets/company_posting_card.dart';

/// S16 – İlanlarım: Yayında / Taslak / Kapalı sekmeleri (FR-POST-02..04).
class CompanyPostingsScreen extends ConsumerWidget {
  const CompanyPostingsScreen({super.key});

  static const _tabs = [
    (status: PostingStatus.published, label: 'Yayında', empty: 'Yayında ilanınız yok.'),
    (status: PostingStatus.draft, label: 'Taslak', empty: 'Taslak ilanınız yok.'),
    (status: PostingStatus.closed, label: 'Kapalı', empty: 'Kapalı ilanınız yok.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(myCompanyProvider);
    void create() => context.push(AppRoutes.postingNew);
    return DefaultTabController(
      length: _tabs.length,
      child: AppScaffold(
        title: 'İlanlarım',
        floatingActionButton: company.value == null
            ? null
            : RoleGate(
                permission: Permission.postingCreate,
                child: FloatingActionButton.extended(
                  onPressed: create,
                  icon: const Icon(Icons.add),
                  label: const Text('Yeni ilan'),
                ),
              ),
        body: AsyncValueView<Company?>(
          value: company,
          onRetry: () => ref.invalidate(myCompanyProvider),
          isEmpty: (company) => company == null,
          empty: EmptyView(
            message: 'İlan oluşturmak için önce şirket bilgilerinizi girin.',
            icon: Icons.business_outlined,
            actionLabel: 'Şirket profiline git',
            onAction: () => context.go(AppRoutes.companyProfile),
          ),
          data: (company) => Column(
            children: [
              AppTabBar(labels: [for (final tab in _tabs) tab.label]),
              Expanded(
                child: AsyncValueView<List<Posting>>(
                  value: ref.watch(myPostingsProvider),
                  onRetry: () => ref.invalidate(myPostingsProvider),
                  data: (postings) => TabBarView(
                    children: [
                      for (final tab in _tabs)
                        _PostingTab(
                          postings: postings.where((posting) => posting.status == tab.status).toList(),
                          company: company!,
                          empty: postings.isEmpty
                              ? EmptyView(
                                  message: 'Henüz ilan oluşturmadınız.',
                                  icon: Icons.work_outline,
                                  actionLabel: 'İlk ilanını oluştur',
                                  onAction: create,
                                )
                              : EmptyView(message: tab.empty, icon: Icons.work_outline),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostingTab extends StatelessWidget {
  const _PostingTab({required this.postings, required this.company, required this.empty});

  final List<Posting> postings;
  final Company company;
  final EmptyView empty;

  @override
  Widget build(BuildContext context) {
    // Not da listeyle birlikte kayar; küçük ekranda ilanlara yer kalsın.
    final header = [
      if (!company.isApproved) const _NotApprovedNote(),
      if (postings.isEmpty) empty,
    ];
    return ListView.separated(
      // Alttaki boşluk son kartın "Yeni ilan" butonunun altında kalmasını önler.
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.screen, AppSpacing.screen, 96),
      itemCount: header.length + postings.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, index) => index < header.length
          ? header[index]
          : CompanyPostingCard(posting: postings[index - header.length], company: company),
    );
  }
}

class _NotApprovedNote extends StatelessWidget {
  const _NotApprovedNote();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Icon(Icons.info_outline, color: scheme.primary),
          Expanded(
            child: Text(
              'Şirketiniz henüz onaylı değil. Taslak hazırlayabilirsiniz, ilan onaydan sonra yayınlanır.',
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

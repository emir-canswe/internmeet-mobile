import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/permission.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/widgets/role_gate.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../company/domain/entities/company.dart';
import '../../../company/presentation/providers/company_providers.dart';
import '../../../company/presentation/widgets/company_status_banner.dart';
import '../../../posting/domain/entities/posting.dart';
import '../../../posting/presentation/providers/posting_providers.dart';
import '../../../report/presentation/providers/report_providers.dart';
import 'home_layout.dart';
import 'home_section.dart';
import 'quick_action_tile.dart';

/// Şirketin ana sayfası: onay durumu, sayılar ve ilan bazlı başvurular (FR-COMP-04).
class CompanyHomeView extends ConsumerWidget {
  const CompanyHomeView({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companyId = user.companyId;
    if (companyId == null) {
      return HomeLayout(
        user: user,
        onRefresh: () => ref.invalidate(myCompanyProvider),
        children: [
          EmptyView(
            message: 'İlan yayınlamak için önce şirket bilgilerinizi girin.',
            icon: Icons.business_outlined,
            actionLabel: 'Şirket profiline git',
            onAction: () => context.go(AppRoutes.companyProfile),
          ),
        ],
      );
    }

    final company = ref.watch(myCompanyProvider);
    final newApplications = newApplicationCountProvider(companyId);
    return HomeLayout(
      user: user,
      onRefresh: () => ref
        ..invalidate(myCompanyProvider)
        ..invalidate(myPostingsProvider)
        ..invalidate(newApplications),
      children: [
        AsyncValueView<Company?>(
          value: company,
          onRetry: () => ref.invalidate(myCompanyProvider),
          compact: true,
          data: (company) => _CompanyStatusCard(company),
        ),
        StatGrid(cards: [
          StatCard(
            label: 'Aktif ilan',
            icon: Icons.work_outline,
            value: company.whenData((company) => company?.activePostingCount ?? 0),
            onRetry: () => ref.invalidate(myCompanyProvider),
            onTap: () => context.go(AppRoutes.companyPostings),
          ),
          StatCard(
            label: 'Yeni başvuru',
            icon: Icons.person_add_alt_outlined,
            value: ref.watch(newApplications),
            onRetry: () => ref.invalidate(newApplications),
            onTap: () => context.go(AppRoutes.companyApplications),
          ),
        ]),
        const QuickActionTile(label: 'Raporlarım', icon: Icons.bar_chart_outlined, route: AppRoutes.reports, push: true),
        HomeSection(
          title: 'İlanlara göre başvurular',
          child: AsyncValueView<List<Posting>>(
            value: ref.watch(myPostingsProvider).whenData(_mostApplied),
            onRetry: () => ref.invalidate(myPostingsProvider),
            compact: true,
            isEmpty: (postings) => postings.isEmpty,
            empty: const EmptyView(message: 'Yayında ilanınız yok.', icon: Icons.work_outline, compact: true),
            data: (postings) => Column(
              spacing: AppSpacing.md,
              children: [for (final posting in postings) _PostingRow(posting)],
            ),
          ),
        ),
      ],
    );
  }

  /// Yayındaki ilanlardan en çok başvuru alan beşi.
  static List<Posting> _mostApplied(List<Posting> postings) =>
      (postings.where((posting) => posting.isPublished).toList()
            ..sort((a, b) => b.applicationCount.compareTo(a.applicationCount)))
          .take(5)
          .toList();
}

/// Onaylı değilse uyarı kutusu ve pasif "Yeni ilan" butonu (DASH-R4).
class _CompanyStatusCard extends StatelessWidget {
  const _CompanyStatusCard(this.company);

  final Company? company;

  @override
  Widget build(BuildContext context) {
    final isApproved = company?.isApproved ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (company case final company? when !isApproved)
          CompanyStatusBanner(company: company, onResubmit: () => context.push(AppRoutes.companyProfileEdit)),
        RoleGate(
          permission: Permission.postingCreate,
          child: AppButton(
            label: 'Yeni ilan',
            icon: Icons.add,
            onPressed: isApproved ? () => context.push(AppRoutes.postingNew) : null,
          ),
        ),
      ],
    );
  }
}

class _PostingRow extends StatelessWidget {
  const _PostingRow(this.posting);

  final Posting posting;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      onTap: () => context.go(AppRoutes.companyApplicationsOf(posting.id)),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          const IconBadge(Icons.work_outline),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(posting.info.title, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  '${posting.applicationCount} başvuru · ${posting.acceptedCount} kabul',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

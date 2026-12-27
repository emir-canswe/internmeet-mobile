import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/company_status.dart';
import '../providers/company_providers.dart';
import 'company_review_sheet.dart';

/// S21'in tek sekmesi: seçilen durumdaki şirketler.
class CompanyListTab extends ConsumerWidget {
  const CompanyListTab({super.key, required this.status, required this.emptyMessage});

  final CompanyStatus status;
  final String emptyMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limit = ref.watch(companyListLimitProvider(status));
    return AsyncValueView<List<Company>>(
      value: ref.watch(companiesByStatusProvider(status)),
      onRetry: () => ref.invalidate(companiesByStatusProvider(status)),
      isEmpty: (companies) => companies.isEmpty,
      empty: EmptyView(message: emptyMessage, icon: Icons.business_outlined),
      data: (companies) => ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.screen),
        // Liste sınıra ulaştıysa arkasında başka kayıt olabilir.
        itemCount: companies.length + (companies.length >= limit ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) => index == companies.length
            ? TextButton(
                onPressed: () => ref.read(companyListLimitProvider(status).notifier).showMore(),
                child: const Text('Daha fazla göster'),
              )
            : _CompanyCard(company: companies[index]),
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.company});

  final Company company;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final info = company.info;
    return AppCard(
      onTap: () => CompanyReviewSheet.show(context, company),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          InitialsAvatar(info.name),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(info.name, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  [
                    '${info.sectorName} · ${info.cityName}',
                    if (company.createdAt case final date?) 'Kayıt: ${AppDateFormat.date(date)}',
                  ].join('\n'),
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

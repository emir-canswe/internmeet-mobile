import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/posting.dart';
import 'posting_tag.dart';

/// S07'nin içeriği: başlık, şirket, kontenjan, son tarih, açıklama ve yetenekler (FR-POST-06).
class PostingDetails extends StatelessWidget {
  const PostingDetails({super.key, required this.posting});

  final Posting posting;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final info = posting.info;
    Widget heading(String title) => Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
          child: Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!posting.isPublished) ...[
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusChip(status: posting.status.code),
              if (posting.closedReason case final reason?) Text(reason.displayName),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(info.title, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => context.push(AppRoutes.companyPublicOf(posting.companyId)),
            icon: const Icon(Icons.business_outlined),
            label: Text(posting.companyName),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: _Highlight(
                  icon: Icons.groups_outlined,
                  label: 'Kalan kontenjan',
                  value: '${posting.remainingQuota}/${info.quota}',
                ),
              ),
              Expanded(
                child: _Highlight(
                  icon: Icons.event_outlined,
                  label: 'Son başvuru',
                  value: AppDateFormat.date(info.deadline),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        InfoRow('Şehir', info.cityName),
        InfoRow('Sektör', info.sectorName),
        InfoRow('Çalışma şekli', info.workMode.displayName),
        InfoRow('Staj türü', info.internshipType.displayName),
        InfoRow('Süre', '${info.durationWeeks} hafta'),
        heading('Açıklama'),
        Text(info.description, style: text.bodyLarge?.copyWith(color: scheme.onSurface)),
        if (info.skillNames.isNotEmpty) ...[
          heading('Aranan yetenekler'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [for (final skill in info.skillNames) PostingTag(label: skill)],
          ),
        ],
      ],
    );
  }
}

/// Öne çıkan bilgi kutusu.
class _Highlight extends StatelessWidget {
  const _Highlight({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: text.bodySmall?.copyWith(color: scheme.onPrimaryContainer)),
          Text(
            value,
            style: text.titleMedium?.copyWith(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_tag.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/posting.dart';

/// S07'nin içeriği: başlık, şirket, kontenjan, son tarih, açıklama ve yetenekler (FR-POST-06).
class PostingDetails extends StatelessWidget {
  const PostingDetails({super.key, required this.posting});

  final Posting posting;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final info = posting.info;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        AppCard(
          child: Column(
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.lg,
                children: [
                  InitialsAvatar(posting.companyName, size: 56),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(info.title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                        TextButton.icon(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          onPressed: () => context.push(AppRoutes.companyPublicOf(posting.companyId)),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.chevron_right, size: 20),
                          label: Text(posting.companyName),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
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
            ],
          ),
        ),
        _Section(
          title: 'Staj bilgileri',
          child: Column(
            children: [
              InfoRow('Şehir', info.cityName),
              InfoRow('Sektör', info.sectorName),
              InfoRow('Çalışma şekli', info.workMode.displayName),
              InfoRow('Staj türü', info.internshipType.displayName),
              InfoRow('Süre', '${info.durationWeeks} hafta'),
            ],
          ),
        ),
        _Section(title: 'Açıklama', child: Text(info.description, style: text.bodyMedium)),
        if (info.skillNames.isNotEmpty)
          _Section(
            title: 'Aranan yetenekler',
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [for (final skill in info.skillNames) AppTag(label: skill)],
            ),
          ),
      ],
    );
  }
}

/// Başlıklı içerik kartı.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
          child,
        ],
      ),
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
        color: scheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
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

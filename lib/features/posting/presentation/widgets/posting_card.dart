import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../domain/entities/posting.dart';
import 'posting_tag.dart';
import 'save_posting_button.dart';

/// İlan listesindeki kart (S06, S08). Dokununca ilan detayı açılır.
class PostingCard extends StatelessWidget {
  const PostingCard({super.key, required this.posting});

  final Posting posting;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final info = posting.info;
    final muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: () => context.push(AppRoutes.postingDetailOf(posting.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(info.title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: AppSpacing.xs),
                        Text(posting.companyName, style: text.bodyMedium?.copyWith(color: scheme.primary)),
                      ],
                    ),
                  ),
                  SavePostingButton(posting: posting),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  PostingTag(icon: Icons.place_outlined, label: info.cityName),
                  PostingTag(icon: Icons.laptop_mac_outlined, label: info.workMode.displayName),
                  PostingTag(icon: Icons.school_outlined, label: info.internshipType.displayName),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.lg,
                children: [
                  Text('Son başvuru: ${AppDateFormat.date(info.deadline)}', style: muted),
                  Text(
                    posting.remainingQuota == 0 ? 'Kontenjan dolu' : 'Kalan kontenjan: ${posting.remainingQuota}',
                    style: muted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

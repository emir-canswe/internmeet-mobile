import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_tag.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../domain/entities/posting.dart';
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
    return AppCard(
      onTap: () => context.push(AppRoutes.postingDetailOf(posting.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(posting.companyName),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(info.title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(posting.companyName, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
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
              AppTag(icon: Icons.place_outlined, label: info.cityName),
              AppTag(icon: Icons.laptop_mac_outlined, label: info.workMode.displayName),
              AppTag(icon: Icons.school_outlined, label: info.internshipType.displayName),
            ],
          ),
          const Divider(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              _Fact(Icons.event_outlined, 'Son başvuru: ${AppDateFormat.date(info.deadline)}'),
              _Fact(
                Icons.groups_outlined,
                posting.remainingQuota == 0 ? 'Kontenjan dolu' : 'Kalan kontenjan: ${posting.remainingQuota}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(icon, size: 16, color: color),
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color)),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/application_status.dart';

/// Başvuru detay sayfalarının üst kartı: öğrenci ilanı (S12), şirket adayı (S19) görür.
class ApplicationHeader extends StatelessWidget {
  const ApplicationHeader({
    super.key,
    required this.avatarName,
    required this.title,
    required this.subtitle,
    required this.status,
    this.action,
  });

  final String avatarName;
  final String title;
  final String subtitle;
  final ApplicationStatus status;

  /// Durumun yanındaki buton (ör. "İlanı gör").
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.lg,
            children: [
              InitialsAvatar(avatarName, size: 56),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    Text(
                      subtitle,
                      style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [StatusChip(status: status.code), ?action],
          ),
        ],
      ),
    );
  }
}

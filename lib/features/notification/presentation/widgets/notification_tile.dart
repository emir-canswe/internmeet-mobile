import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_type.dart';

/// Tek bildirim. Okunmamışlar kalın yazılır ve noktayla işaretlenir (docs/05 S23).
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  static IconData iconOf(NotificationType type) => switch (type) {
        NotificationType.applicationStatus => Icons.assignment_turned_in_outlined,
        NotificationType.newApplication => Icons.person_add_alt_outlined,
        NotificationType.companyReview => Icons.verified_outlined,
        NotificationType.interview => Icons.event_outlined,
        NotificationType.system => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isUnread = !notification.isRead;
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          IconBadge(iconOf(notification.type), color: isUnread ? null : scheme.onSurfaceVariant),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  notification.title,
                  style: text.titleSmall?.copyWith(fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500),
                ),
                Text(notification.body, style: text.bodyMedium),
                Text(
                  AppDateFormat.relative(notification.createdAt ?? DateTime.now()),
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (isUnread)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Icon(Icons.circle, size: 10, color: scheme.primary, semanticLabel: 'Okunmadı'),
            ),
        ],
      ),
    );
  }
}

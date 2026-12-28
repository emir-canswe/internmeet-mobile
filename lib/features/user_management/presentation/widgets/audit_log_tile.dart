import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../domain/entities/audit_action.dart';
import '../../domain/entities/audit_log.dart';
import '../providers/audit_logs_provider.dart';

/// S28'deki tek kayıt: işlem, hedef, yapan ve tarih. Salt okunur.
class AuditLogTile extends ConsumerWidget {
  const AuditLogTile({super.key, required this.log});

  final AuditLog log;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Ad okunamazsa kayıt yine görünür, yalnızca rol yazar.
    final actorName = ref.watch(actorNameProvider(log.actorId)).value;
    final actor = [?actorName, log.actorRole.displayName].join(' · ');
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          IconBadge(_iconOf(log.action), color: _isNegative(log.action) ? scheme.error : null),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log.action.displayName, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpacing.xs),
                Text(log.targetName, style: text.bodyMedium),
                if (log.description case final description?) Text(description, style: text.bodyMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Yapan: $actor${log.createdAt == null ? '' : '\n${AppDateFormat.dateTime(log.createdAt!)}'}',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconOf(AuditAction action) => switch (action) {
        AuditAction.userRoleChanged => Icons.badge_outlined,
        AuditAction.userDeactivated => Icons.person_off_outlined,
        AuditAction.userActivated => Icons.person_outline,
        AuditAction.companyApproved => Icons.verified_outlined,
        AuditAction.companyRejected => Icons.cancel_outlined,
        AuditAction.postingRemoved => Icons.work_off_outlined,
        AuditAction.rolePermissionChanged => Icons.admin_panel_settings_outlined,
      };

  static bool _isNegative(AuditAction action) => switch (action) {
        AuditAction.userDeactivated || AuditAction.companyRejected || AuditAction.postingRemoved => true,
        _ => false,
      };
}

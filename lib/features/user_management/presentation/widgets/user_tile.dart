import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_tag.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/domain/entities/app_user.dart';
import 'user_action_sheet.dart';

/// S25'teki kullanıcı kartı: ad, e-posta, rol ve hesap durumu.
class UserTile extends StatelessWidget {
  const UserTile({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: () => UserActionSheet.show(context, user),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          InitialsAvatar(user.fullName),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                Text(user.email, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    AppTag(label: user.role.displayName),
                    StatusChip(status: user.isActive ? 'active' : 'inactive'),
                  ],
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

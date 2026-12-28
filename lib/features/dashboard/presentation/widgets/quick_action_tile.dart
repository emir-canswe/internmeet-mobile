import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/widgets/role_gate.dart';

/// Başka bir sayfayı açan satır.
class QuickActionTile extends StatelessWidget {
  const QuickActionTile({
    super.key,
    required this.label,
    required this.icon,
    required this.route,
    this.push = false,
  });

  final String label;
  final IconData icon;
  final String route;

  /// Alt menüde olmayan sayfalar için true: ana sayfanın üstüne açılır, geri tuşuyla dönülür.
  final bool push;

  @override
  Widget build(BuildContext context) {
    final tile = AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      onTap: () => push ? context.push(route) : context.go(route),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          IconBadge(icon),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ],
      ),
    );
    // Açacağı sayfanın yetkisi kaldırılmışsa satır görünmez (ROLE-R2).
    final permission = permissionFor(route);
    return permission == null ? tile : RoleGate(permission: permission, child: tile);
  }
}

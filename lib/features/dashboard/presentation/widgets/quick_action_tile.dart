import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';

/// Başka bir sayfayı açan satır.
class QuickActionTile extends StatelessWidget {
  const QuickActionTile({super.key, required this.label, required this.icon, required this.route, this.push = false});

  final String label;
  final IconData icon;
  final String route;

  /// Alt menüde olmayan sayfalar için true: ana sayfanın üstüne açılır, geri tuşuyla dönülür.
  final bool push;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      leading: Icon(icon, color: scheme.primary),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => push ? context.push(route) : context.go(route),
    );
  }
}

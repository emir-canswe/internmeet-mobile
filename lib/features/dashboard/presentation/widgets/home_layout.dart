import 'package:flutter/material.dart';

import '../../../../core/widgets/refreshable_page.dart';
import '../../../auth/domain/entities/app_user.dart';

/// Dört ana sayfanın ortak düzeni: selamlama, kartlar ve aşağı çekince yenileme (DASH-R3).
class HomeLayout extends StatelessWidget {
  const HomeLayout({super.key, required this.user, required this.onRefresh, required this.children});

  final AppUser user;
  final VoidCallback onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return RefreshablePage(
      onRefresh: onRefresh,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Merhaba, ${user.fullName}', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            Text(user.role.displayName, style: text.bodyMedium?.copyWith(color: muted)),
          ],
        ),
        ...children,
      ],
    );
  }
}

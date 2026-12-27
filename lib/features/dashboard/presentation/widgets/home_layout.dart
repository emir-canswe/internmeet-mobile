import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../auth/domain/entities/app_user.dart';

/// Dört ana sayfanın ortak düzeni: selamlama, kartlar ve aşağı çekince yenileme (DASH-R3).
class HomeLayout extends StatelessWidget {
  const HomeLayout({super.key, required this.user, required this.onRefresh, required this.children});

  final AppUser user;

  /// Sayfadaki bütün verileri yeniden okutur.
  final VoidCallback onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(), // içerik kısa olsa da aşağı çekilebilsin
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xl,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Merhaba, ${user.fullName}',
                        style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text(user.role.displayName, style: text.bodyMedium?.copyWith(color: muted)),
                  ],
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

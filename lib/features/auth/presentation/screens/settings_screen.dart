import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/use_case.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/entities/app_user.dart';
import '../providers/auth_use_case_providers.dart';
import '../providers/current_user_provider.dart';

/// S24 – Ayarlar. Bu bölümde profil bilgisi ve çıkış (FR-AUTH-06) var; tema, şifre değiştirme ve
/// hesap silme 06'nın ikinci bölümünde eklenecek.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Çıkış yap',
      message: 'Hesabından çıkmak istediğine emin misin?',
      confirmLabel: 'Çıkış yap',
    );
    if (!confirmed) return;
    final result = await ref.read(signOutUseCaseProvider)(const NoParams());
    if (!context.mounted) return;
    result.when(
      success: (_) => context.go(AppRoutes.login),
      failure: (f) => showAppSnackBar(context, f.message, isError: true),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final scheme = Theme.of(context).colorScheme;
    return AppScaffold(
      title: 'Ayarlar',
      showNavigation: false,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          if (user != null) _ProfileCard(user: user),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error),
            ),
            onPressed: () => _signOut(context, ref),
            icon: const Icon(Icons.logout),
            label: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: scheme.primary,
              child: Text(
                user.fullName.isEmpty ? '?' : user.fullName.characters.first.toUpperCase(),
                style: text.titleLarge?.copyWith(color: scheme.onPrimary),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullName, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  Text(user.email, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(user.role.displayName, style: text.labelLarge?.copyWith(color: scheme.primary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

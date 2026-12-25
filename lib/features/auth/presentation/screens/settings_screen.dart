import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_info.dart';
import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/utils/use_case.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/entities/app_user.dart';
import '../providers/auth_use_case_providers.dart';
import '../providers/current_user_provider.dart';
import '../widgets/change_password_sheet.dart';
import '../widgets/delete_account_sheet.dart';

/// S24 – Ayarlar: profil bilgisi, tema (FR-SET-01), şifre değiştirme (FR-SET-02), hesap silme (FR-SET-03),
/// çıkış (FR-AUTH-06) ve uygulama sürümü.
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
          const _SectionTitle('Görünüm'),
          const _ThemeSelector(),
          const _SectionTitle('Hesap'),
          Card(
            elevation: 0,
            color: scheme.surfaceContainer,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.lock_reset, color: scheme.primary),
                  title: const Text('Şifre değiştir'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => ChangePasswordSheet.show(context),
                ),
                if (user != null && _canDeleteAccount(user.role))
                  ListTile(
                    leading: Icon(Icons.delete_outline, color: scheme.error),
                    title: Text('Hesabı sil', style: TextStyle(color: scheme.error)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => DeleteAccountSheet.show(context),
                  ),
              ],
            ),
          ),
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
          const SizedBox(height: AppSpacing.xl),
          Text(
            '${AppInfo.name} ${AppInfo.version}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// FR-SET-03: yönetici hesapları buradan silinemez.
bool _canDeleteAccount(AppRole role) => role == AppRole.student || role == AppRole.company;

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xl, AppSpacing.xs, AppSpacing.sm),
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      );
}

class _ThemeSelector extends ConsumerWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SegmentedButton<ThemeMode>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: ThemeMode.light, label: Text('Açık')),
        ButtonSegment(value: ThemeMode.dark, label: Text('Koyu')),
        ButtonSegment(value: ThemeMode.system, label: Text('Sistem')),
      ],
      selected: {ref.watch(themeModeProvider)},
      onSelectionChanged: (selection) => ref.read(themeModeProvider.notifier).select(selection.first),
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_info.dart';
import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/utils/use_case.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/widgets/initials_avatar.dart';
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
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const IconBadge(Icons.lock_reset),
                  title: const Text('Şifre değiştir'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => ChangePasswordSheet.show(context),
                ),
                if (user != null && _canDeleteAccount(user.role))
                  ListTile(
                    leading: IconBadge(Icons.delete_outline, color: scheme.error),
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
    return AppSegmentedControl<ThemeMode>(
      segments: const [
        (value: ThemeMode.light, label: 'Açık', icon: Icons.light_mode_outlined),
        (value: ThemeMode.dark, label: 'Koyu', icon: Icons.dark_mode_outlined),
        (value: ThemeMode.system, label: 'Sistem', icon: Icons.phone_android),
      ],
      selected: ref.watch(themeModeProvider),
      onChanged: ref.read(themeModeProvider.notifier).select,
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final brand = Theme.of(context).extension<BrandColors>()!;
    final text = Theme.of(context).textTheme;
    final muted = brand.onHeader.withValues(alpha: 0.85);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: brand.headerGradient,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          InitialsAvatar(
            user.fullName,
            size: 60,
            background: brand.onHeader.withValues(alpha: 0.16),
            foreground: brand.onHeader,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: text.titleMedium?.copyWith(color: brand.onHeader, fontWeight: FontWeight.w800),
                ),
                Text(user.email, style: text.bodyMedium?.copyWith(color: muted)),
                Text(user.role.displayName, style: text.labelLarge?.copyWith(color: muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

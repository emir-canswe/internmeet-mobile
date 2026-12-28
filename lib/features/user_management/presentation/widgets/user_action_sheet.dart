import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/form_sheet.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../providers/user_action_controller.dart';

/// S25 – Seçilen kullanıcının rolünü ve hesap durumunu değiştirme (FR-ADM-02, FR-ADM-03).
class UserActionSheet extends ConsumerStatefulWidget {
  const UserActionSheet({super.key, required this.user});

  final AppUser user;

  static Future<void> show(BuildContext context, AppUser user) =>
      FormSheet.show(context, UserActionSheet(user: user));

  @override
  ConsumerState<UserActionSheet> createState() => _UserActionSheetState();
}

class _UserActionSheetState extends ConsumerState<UserActionSheet> {
  late AppRole _role = widget.user.role;
  String? _error;

  Future<void> _changeRole() async {
    final user = widget.user;
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Rolü değiştir',
      message: [
        '${user.fullName} artık "${_role.displayName}" olacak.',
        // USR-R4
        if (user.role == AppRole.company)
          'Kullanıcının şirket bağlantısı korunur ancak şirket işlemleri yapamaz.',
      ].join('\n\n'),
      confirmLabel: 'Değiştir',
    );
    if (confirmed) await _submit((controller) => controller.changeRole(user, _role), 'Rol değiştirildi.');
  }

  Future<void> _toggleActive() async {
    final user = widget.user;
    final confirmed = await ConfirmDialog.show(
      context,
      title: user.isActive ? 'Hesabı pasifleştir' : 'Hesabı aktifleştir',
      message: user.isActive
          ? '${user.fullName} oturumdan çıkarılacak ve yeniden giriş yapamayacak.'
          : '${user.fullName} yeniden giriş yapabilecek.',
      confirmLabel: user.isActive ? 'Pasifleştir' : 'Aktifleştir',
      isDestructive: user.isActive,
    );
    if (!confirmed) return;
    await _submit(
      (controller) => controller.setActive(user, isActive: !user.isActive),
      user.isActive ? 'Hesap pasifleştirildi.' : 'Hesap aktifleştirildi.',
    );
  }

  Future<void> _submit(Future<Failure?> Function(UserActionController) action, String success) async {
    if (!mounted) return;
    setState(() => _error = null);
    final failure = await action(ref.read(userActionControllerProvider.notifier));
    if (!mounted) return;
    if (failure != null) {
      setState(() => _error = failure.message);
      return;
    }
    showAppSnackBar(context, success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final isSelf = ref.watch(sessionProvider).userId == user.uid;
    final isLoading = ref.watch(userActionControllerProvider).isLoading;
    return FormSheet(
      title: user.fullName,
      description: user.email,
      isBusy: isLoading,
      errorMessage: _error,
      children: isSelf ? [_selfNote()] : _actions(isLoading),
    );
  }

  /// USR-R3: admin kendi hesabında değişiklik yapamaz, butonlar hiç gösterilmez.
  Widget _selfNote() => Text(
        'Bu sizin hesabınız. Kendi rolünüzü ve hesap durumunuzu değiştiremezsiniz.',
        style: Theme.of(context).textTheme.bodyMedium,
      );

  List<Widget> _actions(bool isLoading) {
    final user = widget.user;
    final error = Theme.of(context).colorScheme.error;
    return [
      AppDropdownField<AppRole>(
        label: 'Rol',
        prefixIcon: Icons.badge_outlined,
        values: AppRole.assignable,
        labelOf: (role) => role.displayName,
        // Kayıttaki rol tanınmıyorsa alan boş gelir, admin geçerli bir rol seçer.
        value: AppRole.assignable.contains(_role) ? _role : null,
        enabled: !isLoading,
        onChanged: (role) => setState(() => _role = role),
      ),
      const SizedBox(height: AppSpacing.lg),
      AppButton(
        label: 'Rolü değiştir',
        isLoading: isLoading,
        onPressed: _role == user.role ? null : _changeRole,
      ),
      const SizedBox(height: AppSpacing.md),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: user.isActive ? error : null,
          side: user.isActive ? BorderSide(color: error) : null,
        ),
        onPressed: isLoading ? null : _toggleActive,
        child: Text(user.isActive ? 'Pasifleştir' : 'Aktifleştir'),
      ),
    ];
  }
}

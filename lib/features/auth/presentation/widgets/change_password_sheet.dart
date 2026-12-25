import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_sheet.dart';
import '../providers/change_password_controller.dart';

/// S24 – Şifre değiştir (FR-SET-02).
class ChangePasswordSheet extends ConsumerStatefulWidget {
  const ChangePasswordSheet({super.key});

  static Future<void> show(BuildContext context) => FormSheet.show(context, const ChangePasswordSheet());

  @override
  ConsumerState<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    final failure = await ref
        .read(changePasswordControllerProvider.notifier)
        .submit(current: _current.text, newPassword: _newPassword.text);
    if (!mounted) return;
    if (failure != null) {
      setState(() => _error = failure.message);
      return;
    }
    showAppSnackBar(context, 'Şifreniz değiştirildi.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(changePasswordControllerProvider).isLoading;
    return Form(
      key: _formKey,
      child: FormSheet(
        title: 'Şifre değiştir',
        description: 'Güvenliğin için önce mevcut şifreni gir.',
        isBusy: isLoading,
        errorMessage: _error,
        children: [
          AppTextField(
            label: 'Mevcut şifre',
            controller: _current,
            validator: Validators.requiredPassword,
            isPassword: true,
            prefixIcon: Icons.lock_outline,
            autofillHints: const [AutofillHints.password],
            enabled: !isLoading,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Yeni şifre',
            controller: _newPassword,
            validator: Validators.newPassword,
            isPassword: true,
            prefixIcon: Icons.lock_reset,
            helperText: 'En az 8 karakter, harf ve rakam',
            autofillHints: const [AutofillHints.newPassword],
            enabled: !isLoading,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Yeni şifre tekrar',
            validator: (value) => Validators.passwordRepeat(value, _newPassword.text),
            isPassword: true,
            prefixIcon: Icons.lock_reset,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            enabled: !isLoading,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: 'Şifreyi Değiştir', isLoading: isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}

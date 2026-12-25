import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/form_sheet.dart';
import '../providers/delete_account_controller.dart';

/// S24 – Hesabı sil (FR-SET-03, AUTH-R7): şifre istenir, ardından onay diyaloğu gösterilir.
class DeleteAccountSheet extends ConsumerStatefulWidget {
  const DeleteAccountSheet({super.key});

  static Future<void> show(BuildContext context) => FormSheet.show(context, const DeleteAccountSheet());

  @override
  ConsumerState<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<DeleteAccountSheet> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Hesabını sil',
      message: 'Bu işlem geri alınamaz. Hesabını silmek istediğine emin misin?',
      confirmLabel: 'Hesabı sil',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _error = null);
    // Silme sırasında oturum kapanır ve router bu sayfayı kaldırır; mesaj için kök navigator saklanır.
    final navigator = Navigator.of(context, rootNavigator: true);
    final failure = await ref.read(deleteAccountControllerProvider.notifier).submit(_password.text);
    if (mounted && failure != null) {
      setState(() => _error = failure.message);
    } else if (navigator.mounted) {
      showAppSnackBar(navigator.context, failure?.message ?? 'Hesabınız silindi.', isError: failure != null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLoading = ref.watch(deleteAccountControllerProvider).isLoading;
    return Form(
      key: _formKey,
      child: FormSheet(
        title: 'Hesabı sil',
        description: 'Hesabın kalıcı olarak kapanır ve bu hesapla bir daha giriş yapamazsın. '
            'Daha önceki başvuruların ve bilgilerin kayıtlarda kalır.',
        isBusy: isLoading,
        errorMessage: _error,
        children: [
          AppTextField(
            label: 'Mevcut şifre',
            controller: _password,
            validator: Validators.requiredPassword,
            isPassword: true,
            prefixIcon: Icons.lock_outline,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            enabled: !isLoading,
          ),
          const SizedBox(height: AppSpacing.xl),
          Theme(
            data: Theme.of(context).copyWith(
              colorScheme: scheme.copyWith(primary: scheme.error, onPrimary: scheme.onError),
            ),
            child: AppButton(label: 'Hesabımı Sil', isLoading: isLoading, onPressed: _submit),
          ),
        ],
      ),
    );
  }
}

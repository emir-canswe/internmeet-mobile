import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../constants/breakpoints.dart';
import '../errors/failure.dart';
import 'app_button.dart';
import 'app_snack_bar.dart';
import 'confirm_dialog.dart';

/// Tam sayfa formların ortak düzeni: doğrulama, kaydet butonu ve "kaydedilmedi" uyarısı (docs/05 §3.2).
class FormPageLayout extends StatefulWidget {
  const FormPageLayout({
    super.key,
    required this.fieldsBuilder,
    required this.isLoading,
    required this.onSave,
    required this.onSaved,
    required this.onLeave,
    this.submitLabel = 'Kaydet',
    this.successMessage = 'Kaydedildi.',
  });

  /// [enabled], kayıt sürerken false olur.
  final List<Widget> Function(bool enabled) fieldsBuilder;
  final bool isLoading;

  /// Form geçerliyse çağrılır; başarılıysa null döner.
  final Future<Failure?> Function() onSave;
  final VoidCallback onSaved;

  /// Kullanıcı değişiklikleri kaydetmeden çıkmayı onaylayınca çağrılır.
  final VoidCallback onLeave;
  final String submitLabel;
  final String successMessage;

  @override
  State<FormPageLayout> createState() => _FormPageLayoutState();
}

class _FormPageLayoutState extends State<FormPageLayout> {
  final _formKey = GlobalKey<FormState>();
  bool _isDirty = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      showAppSnackBar(context, 'Lütfen işaretli alanları düzeltin.', isError: true);
      return;
    }
    FocusScope.of(context).unfocus();
    final successMessage = widget.successMessage; // kayıt sırasında veri yenilenip değişebilir
    final failure = await widget.onSave();
    if (!mounted) return;
    showAppSnackBar(context, failure?.message ?? successMessage, isError: failure != null);
    if (failure != null) return;
    setState(() => _isDirty = false);
    widget.onSaved();
  }

  Future<void> _confirmLeave() async {
    final leave = await ConfirmDialog.show(
      context,
      title: 'Kaydedilmemiş değişiklik',
      message: 'Değişiklikler kaydedilmedi. Çıkılsın mı?',
      confirmLabel: 'Çık',
      isDestructive: true,
    );
    if (leave && mounted) widget.onLeave();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDirty && !widget.isLoading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !widget.isLoading) _confirmLeave();
      },
      child: Form(
        key: _formKey,
        onChanged: () {
          if (!_isDirty) setState(() => _isDirty = true);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.lg,
                children: [
                  ...widget.fieldsBuilder(!widget.isLoading),
                  AppButton(label: widget.submitLabel, isLoading: widget.isLoading, onPressed: _save),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

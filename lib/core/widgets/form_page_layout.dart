import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../constants/breakpoints.dart';
import '../errors/failure.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'app_snack_bar.dart';
import 'bottom_action_bar.dart';
import 'confirm_dialog.dart';

/// Formun ikinci kaydetme seçeneği (ör. "Taslak kaydet").
typedef FormPageAction = ({String label, Future<Failure?> Function() onSave, String successMessage});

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
    this.isSubmitEnabled = true,
    this.secondaryAction,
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

  /// false ise ana buton pasif görünür (ör. onaysız şirkette "Yayınla").
  final bool isSubmitEnabled;
  final FormPageAction? secondaryAction;

  @override
  State<FormPageLayout> createState() => _FormPageLayoutState();
}

class _FormPageLayoutState extends State<FormPageLayout> {
  final _formKey = GlobalKey<FormState>();
  final _barKey = GlobalKey();
  bool _isDirty = false;

  /// Hata mesajı sabit butonun üstünü kapatmasın.
  void _showError(String message) =>
      showAppSnackBar(context, message, isError: true, bottomInset: _barKey.currentContext?.size?.height ?? 0);

  Future<void> _save(Future<Failure?> Function() onSave, String successMessage) async {
    final invalidFields = _formKey.currentState!.validateGranularly();
    if (invalidFields.isNotEmpty) {
      _showError('Lütfen işaretli alanları düzeltin.');
      // Hatalı alan ekranın dışında kalmış olabilir; ilkine kaydırılır.
      Scrollable.ensureVisible(invalidFields.first.context,
          alignment: 0.1, duration: const Duration(milliseconds: 300));
      return;
    }
    FocusScope.of(context).unfocus();
    final failure = await onSave();
    if (!mounted) return;
    if (failure != null) return _showError(failure.message);
    showAppSnackBar(context, successMessage);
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
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.lg,
                        children: widget.fieldsBuilder(!widget.isLoading),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Form uzun olsa da, klavye açık olsa da kaydet butonu hep görünür.
            BottomActionBar(key: _barKey, child: _buildButtons()),
          ],
        ),
      ),
    );
  }

  Widget _buildButtons() {
    final submit = AppButton(
      label: widget.submitLabel,
      isLoading: widget.isLoading,
      // Değerler basıldığı anda alınır; kayıt sırasında veri yenilenip değişebilir.
      onPressed: widget.isSubmitEnabled ? () => _save(widget.onSave, widget.successMessage) : null,
    );
    final action = widget.secondaryAction;
    if (action == null) return submit;
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            ),
            onPressed: widget.isLoading ? null : () => _save(action.onSave, action.successMessage),
            child: Text(action.label, textAlign: TextAlign.center),
          ),
        ),
        Expanded(child: submit),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/constants/breakpoints.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_snack_bar.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../providers/cv_form_controller.dart';

/// CV formlarının ortak düzeni: doğrulama, kaydet butonu ve "kaydedilmedi" uyarısı (docs/05 §3.2).
class CvFormLayout extends ConsumerStatefulWidget {
  const CvFormLayout({super.key, required this.fieldsBuilder, required this.onSave});

  /// [enabled], kayıt sürerken false olur.
  final List<Widget> Function(bool enabled) fieldsBuilder;

  /// Form geçerliyse çağrılır; başarılıysa null döner.
  final Future<Failure?> Function(CvFormController controller) onSave;

  @override
  ConsumerState<CvFormLayout> createState() => _CvFormLayoutState();
}

class _CvFormLayoutState extends ConsumerState<CvFormLayout> {
  final _formKey = GlobalKey<FormState>();
  bool _isDirty = false;

  void _close() => context.canPop() ? context.pop() : context.go(AppRoutes.cvProfile);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      showAppSnackBar(context, 'Lütfen işaretli alanları düzeltin.', isError: true);
      return;
    }
    FocusScope.of(context).unfocus();
    final failure = await widget.onSave(ref.read(cvFormControllerProvider.notifier));
    if (!mounted) return;
    showAppSnackBar(context, failure?.message ?? 'Kaydedildi.', isError: failure != null);
    if (failure == null) _close();
  }

  Future<void> _confirmLeave() async {
    final leave = await ConfirmDialog.show(
      context,
      title: 'Kaydedilmemiş değişiklik',
      message: 'Değişiklikler kaydedilmedi. Çıkılsın mı?',
      confirmLabel: 'Çık',
      isDestructive: true,
    );
    if (leave && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(cvFormControllerProvider).isLoading;
    return PopScope(
      canPop: !_isDirty && !isLoading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !isLoading) _confirmLeave();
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
                  ...widget.fieldsBuilder(!isLoading),
                  AppButton(label: 'Kaydet', isLoading: isLoading, onPressed: _save),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/forgot_password_controller.dart';
import '../widgets/auth_layout.dart';

/// S04 – Şifremi unuttum (FR-AUTH-04). Gönderimden sonra aynı ekranda sonuç gösterilir.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final failure = await ref.read(forgotPasswordControllerProvider.notifier).submit(_email.text);
    if (!mounted) return;
    if (failure == null) {
      setState(() => _sent = true);
    } else {
      showAppSnackBar(context, failure.message, isError: true);
    }
  }

  void _toLogin() => context.go(AppRoutes.login);

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Şifreni mi unuttun?',
      subtitle: 'E-postana sıfırlama bağlantısı gönderelim.',
      onBack: _toLogin,
      child: _sent ? _buildSent(context) : _buildForm(),
    );
  }

  Widget _buildForm() {
    final isLoading = ref.watch(forgotPasswordControllerProvider).isLoading;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'E-posta',
            controller: _email,
            validator: Validators.email,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.mail_outline,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            enabled: !isLoading,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: 'Bağlantı Gönder', isLoading: isLoading, onPressed: _submit),
          const SizedBox(height: AppSpacing.sm),
          TextButton(onPressed: isLoading ? null : _toLogin, child: const Text('Girişe dön')),
        ],
      ),
    );
  }

  Widget _buildSent(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: scheme.primaryContainer,
            child: Icon(Icons.mark_email_read_outlined, size: 40, color: scheme.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Sıfırlama bağlantısı e-postanıza gönderildi',
          textAlign: TextAlign.center,
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.md),
        // Firebase, hesabın var olup olmadığını güvenlik gereği söylemez; metin de bunu yansıtır.
        Text(
          '${_email.text.trim()} adresine kayıtlı bir hesap varsa e-posta birkaç dakika içinde gelir. '
          'Göremezsen spam klasörüne de bak.',
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(label: 'Girişe Dön', onPressed: _toLogin),
      ],
    );
  }
}

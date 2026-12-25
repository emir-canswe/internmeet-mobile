import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/sign_in_controller.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_switch_link.dart';

/// S02 – Giriş (FR-AUTH-03).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final failure =
        await ref.read(signInControllerProvider.notifier).submit(email: _email.text, password: _password.text);
    if (failure == null) {
      TextInput.finishAutofillContext(); // telefon şifreyi kaydetmeyi önersin
    } else if (mounted) {
      showAppSnackBar(context, failure.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(signInControllerProvider).isLoading;
    return AuthLayout(
      title: 'Tekrar hoş geldin',
      subtitle: 'Staj yolculuğuna kaldığın yerden devam et.',
      showBackButton: false,
      onBack: () => context.go(AppRoutes.postings),
      child: AutofillGroup(
        child: Form(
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
                enabled: !isLoading,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Şifre',
                controller: _password,
                validator: Validators.requiredPassword,
                isPassword: true,
                prefixIcon: Icons.lock_outline,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                enabled: !isLoading,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: isLoading ? null : () => context.go(AppRoutes.forgotPassword),
                  child: const Text('Şifremi unuttum'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(label: 'Giriş Yap', isLoading: isLoading, onPressed: _submit),
              const SizedBox(height: AppSpacing.lg),
              AuthSwitchLink(
                question: 'Hesabın yok mu?',
                action: 'Kayıt ol',
                onPressed: isLoading ? null : () => context.go(AppRoutes.register),
              ),
              TextButton.icon(
                onPressed: isLoading ? null : () => context.go(AppRoutes.postings),
                icon: const Icon(Icons.work_outline, size: 18),
                label: const Text('Giriş yapmadan ilanlara göz at'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/usecases/sign_up_use_case.dart';
import '../providers/sign_up_controller.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_switch_link.dart';
import '../widgets/kvkk_consent_field.dart';
import '../widgets/role_selector.dart';

/// S03 – Kayıt (FR-AUTH-01, FR-AUTH-02).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.initialRole});

  /// Şirket girişinden gelindiyse hesap türü seçili gelir.
  final AppRole? initialRole;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  AppRole? _role;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.validate()) {
      showAppSnackBar(context, 'Eksik ya da hatalı alanlar var.', isError: true);
      return;
    }
    form.save();
    FocusScope.of(context).unfocus();
    final failure = await ref.read(signUpControllerProvider.notifier).submit(
          SignUpParams(fullName: _fullName.text, email: _email.text, password: _password.text, role: _role!),
        );
    if (failure == null) {
      TextInput.finishAutofillContext();
    } else if (mounted) {
      showAppSnackBar(context, failure.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(signUpControllerProvider).isLoading;
    void toLogin() => context.go(AppRoutes.login);

    return AuthLayout(
      title: 'Hesap oluştur',
      subtitle: 'Birkaç bilgiyle InternMeet\'e katıl.',
      onBack: toLogin,
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RoleSelector(
                initialValue: widget.initialRole,
                enabled: !isLoading,
                onSaved: (role) => _role = role,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                label: 'Ad soyad',
                controller: _fullName,
                validator: Validators.fullName,
                keyboardType: TextInputType.name,
                prefixIcon: Icons.person_outline,
                autofillHints: const [AutofillHints.name],
                enabled: !isLoading,
              ),
              const SizedBox(height: AppSpacing.lg),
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
                validator: Validators.newPassword,
                isPassword: true,
                prefixIcon: Icons.lock_outline,
                helperText: 'En az 8 karakter, harf ve rakam',
                autofillHints: const [AutofillHints.newPassword],
                enabled: !isLoading,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Şifre tekrar',
                validator: (value) => Validators.passwordRepeat(value, _password.text),
                isPassword: true,
                prefixIcon: Icons.lock_outline,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                enabled: !isLoading,
              ),
              const SizedBox(height: AppSpacing.sm),
              KvkkConsentField(enabled: !isLoading),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: 'Kayıt Ol', isLoading: isLoading, onPressed: _submit),
              const SizedBox(height: AppSpacing.sm),
              AuthSwitchLink(
                question: 'Zaten hesabın var mı?',
                action: 'Giriş yap',
                onPressed: isLoading ? null : toLogin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Formun altındaki "Hesabın yok mu? Kayıt ol" satırı.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({super.key, required this.question, required this.action, required this.onPressed});

  final String question;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        TextButton(
          onPressed: onPressed,
          child: Text(action, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

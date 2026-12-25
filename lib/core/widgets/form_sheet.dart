import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Alttan açılan formların ortak düzeni (ör. şifre değiştir, sektör ekle).
/// Hata mesajı formun içinde görünür, çünkü SnackBar açık sayfanın arkasında kalır.
class FormSheet extends StatelessWidget {
  const FormSheet({
    super.key,
    required this.title,
    required this.isBusy,
    required this.children,
    this.description,
    this.errorMessage,
  });

  final String title;
  final String? description;

  /// İşlem sürerken sayfa kapatılamaz.
  final bool isBusy;
  final List<Widget> children;
  final String? errorMessage;

  static Future<void> show(BuildContext context, Widget sheet) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        enableDrag: false, // işlem sürerken sürüklenip kapatılmasın
        constraints: const BoxConstraints(maxWidth: 480),
        builder: (_) => sheet,
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return PopScope(
      canPop: !isBusy,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          // Klavye açılınca form üstünde kalsın.
          AppSpacing.xl + MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  tooltip: 'Kapat',
                  onPressed: isBusy ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (description case final description?) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(description, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            ],
            const SizedBox(height: AppSpacing.xl),
            if (errorMessage case final message?) ...[
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: scheme.error),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(message, style: TextStyle(color: scheme.error))),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';

/// Başvuru detay sayfalarındaki başlıklı bölüm (ör. "Ön yazı", "Durum geçmişi").
class ApplicationSection extends StatelessWidget {
  const ApplicationSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: AppSpacing.md),
        child,
      ],
    );
  }
}

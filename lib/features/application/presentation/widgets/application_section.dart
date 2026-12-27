import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';

/// Başvuru detay sayfalarındaki başlıklı bölüm (ör. "Ön yazı", "Durum geçmişi").
class ApplicationSection extends StatelessWidget {
  const ApplicationSection({super.key, required this.title, required this.child, this.isCard = true});

  final String title;
  final Widget child;

  /// İçeriği zaten kartlardan oluşan bölümlerde (ör. CV) false verilir.
  final bool isCard;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: AppSpacing.md),
        child,
      ],
    );
    return isCard ? AppCard(child: content) : content;
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';

/// Ana sayfadaki başlıklı bölüm. [onSeeAll] verilirse yanında "Tümünü gör" çıkar.
class HomeSection extends StatelessWidget {
  const HomeSection({super.key, required this.title, required this.child, this.onSeeAll});

  final String title;
  final Widget child;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ),
            if (onSeeAll != null) TextButton(onPressed: onSeeAll, child: const Text('Tümünü gör')),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}

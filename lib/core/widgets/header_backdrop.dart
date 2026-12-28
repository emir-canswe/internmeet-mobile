import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';

/// Mavi başlık alanlarının süsü: köşede iç içe açık daireler. Giriş, açılış ve ana sayfada kullanılır.
class HeaderBackdrop extends StatelessWidget {
  const HeaderBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).extension<BrandColors>()!.onHeader;
    return ClipRect(
      child: Stack(
        children: [
          _circle(color, size: 260, top: -90, right: -90),
          _circle(color, size: 150, top: -35, right: -35),
          _circle(color, size: 70, bottom: 12, right: 110),
          child,
        ],
      ),
    );
  }

  static Widget _circle(Color color, {required double size, double? top, double? bottom, required double right}) =>
      Positioned(
        top: top,
        bottom: bottom,
        right: right,
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.06)),
          child: SizedBox.square(dimension: size),
        ),
      );
}

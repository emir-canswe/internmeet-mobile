import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';

/// Uygulama logosu: beyaz kare içinde mavi mezuniyet kepi. Mavi başlık alanlarında kullanılır.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Icon(Icons.school_rounded, size: size * 0.6, color: BrandColors.light.headerEnd),
      ),
    );
  }
}

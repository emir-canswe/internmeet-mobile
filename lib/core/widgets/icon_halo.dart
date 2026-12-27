import 'package:flutter/material.dart';

/// İç içe iki açık renkli daire içinde simge; boş, hata ve "gönderildi" görünümlerinde kullanılır.
class IconHalo extends StatelessWidget {
  const IconHalo({super.key, required this.icon, required this.size, this.color});

  final IconData icon;
  final double size;

  /// Verilmezse temanın ana mavisi kullanılır.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Theme.of(context).colorScheme.primary;
    Widget circle(double size, Widget child) => Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.08)),
          child: child,
        );
    return circle(size, circle(size * 0.7, Icon(icon, size: size * 0.36, color: color)));
  }
}

import 'package:flutter/material.dart';

/// Açık renkli yuvarlak köşeli kare içinde simge (ör. sayı kartı, ayar satırı).
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.size = 40, this.color});

  final IconData icon;
  final double size;

  /// Verilmezse ana mavi kullanılır.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.52, color: color),
    );
  }
}

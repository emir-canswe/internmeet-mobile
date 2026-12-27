import 'package:flutter/material.dart';

/// Kişi ya da şirketin baş harfleri. Uygulamada resim yüklenmediği için logo yerine kullanılır.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.name, {super.key, this.size = 48, this.background, this.foreground});

  final String name;
  final double size;

  /// Verilmezse temadaki açık mavi zemin ve mavi yazı kullanılır.
  final Color? background;
  final Color? foreground;

  /// "Test Yazılım A.Ş." → "TY"
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    if (words.isEmpty) return '?';
    // Dart'ın toUpperCase'i Türkçe bilmez: "i" harfi "İ" olmalıdır.
    return words.take(2).map((word) => word.characters.first.replaceAll('i', 'İ').toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background ?? scheme.primaryContainer,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Text(
          initialsOf(name),
          textScaler: TextScaler.noScaling, // kutu sabit boyutlu; büyük yazıda taşmasın
          style: TextStyle(
            fontSize: size * 0.36,
            fontWeight: FontWeight.w800,
            color: foreground ?? scheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

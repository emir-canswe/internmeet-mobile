import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Ayarlar'da seçilen tema (FR-SET-01); varsayılan beyaz–mavi açık tema (05 §2.1).
/// Seçim yalnızca uygulama açıkken geçerlidir, telefona henüz kaydedilmiyor.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  void select(ThemeMode mode) => state = mode;
}

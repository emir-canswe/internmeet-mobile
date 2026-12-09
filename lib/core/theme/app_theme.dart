import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import 'status_colors.dart';

/// Material 3 tema – docs/05-ui-ux-guidelines.md §2.1.
class AppTheme {
  const AppTheme._();

  static const _seed = Color(0xFF3D5AFE);

  static ThemeData get light => _build(Brightness.light, StatusColors.light);

  static ThemeData get dark => _build(Brightness.dark, StatusColors.dark);

  static ThemeData _build(Brightness brightness, StatusColors statusColors) {
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: [statusColors],
      cardTheme: const CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.cardRadius)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}

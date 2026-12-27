import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import 'brand_colors.dart';
import 'chart_colors.dart';
import 'status_colors.dart';

/// Material 3 tema, beyaz–mavi – docs/05-ui-ux-guidelines.md §2.1.
class AppTheme {
  const AppTheme._();

  static const _seed = Color(0xFF1456D9);

  static ThemeData get light => _build(_lightScheme, StatusColors.light, BrandColors.light, ChartColors.light);

  static ThemeData get dark => _build(
        ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
        StatusColors.dark,
        BrandColors.dark,
        ChartColors.dark,
      );

  /// Zeminler beyaz, yardımcı yüzeyler çok açık mavi, ana renk mavi.
  static final _lightScheme = ColorScheme.fromSeed(seedColor: _seed).copyWith(
    primary: _seed,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFDCE8FF),
    onPrimaryContainer: const Color(0xFF0A2A6B),
    secondaryContainer: const Color(0xFFDCE8FF),
    onSecondaryContainer: const Color(0xFF0A2A6B),
    surface: Colors.white,
    onSurface: const Color(0xFF0F1E3D),
    onSurfaceVariant: const Color(0xFF4A5B7C),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: const Color(0xFFF7FAFF),
    surfaceContainer: const Color(0xFFF1F6FF),
    surfaceContainerHigh: const Color(0xFFE9F1FF),
    surfaceContainerHighest: const Color(0xFFE1EBFD),
    outline: const Color(0xFF7485A8),
    outlineVariant: const Color(0xFFD3DFF5),
  );

  static ThemeData _build(
    ColorScheme scheme,
    StatusColors statusColors,
    BrandColors brandColors,
    ChartColors chartColors,
  ) {
    const controlRadius = BorderRadius.all(Radius.circular(AppSpacing.controlRadius));
    const controlShape = RoundedRectangleBorder(borderRadius: controlRadius);
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(borderRadius: controlRadius, borderSide: BorderSide(color: color, width: width));

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [statusColors, brandColors, chartColors],
      cardTheme: const CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.cardRadius)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: controlShape)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: controlShape)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: inputBorder(scheme.outlineVariant),
        enabledBorder: inputBorder(scheme.outlineVariant),
        focusedBorder: inputBorder(scheme.primary, 2),
        errorBorder: inputBorder(scheme.error),
        focusedErrorBorder: inputBorder(scheme.error, 2),
        errorMaxLines: 2,
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: controlShape),
    );
  }
}

import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import 'brand_colors.dart';
import 'chart_colors.dart';
import 'status_colors.dart';

/// Material 3 tema, beyaz–mavi – docs/05-ui-ux-guidelines.md §2.1.
class AppTheme {
  const AppTheme._();

  static const _seed = Color(0xFF1456D9);

  static const fontFamily = 'PlusJakartaSans';

  static ThemeData get light => _build(_lightScheme, StatusColors.light, BrandColors.light, ChartColors.light);

  static ThemeData get dark => _build(
        // Üretilen tonlar mora kaçtığı için ana renkler mavi olarak elle verilir.
        ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark).copyWith(
          primary: const Color(0xFF7DB0FF),
          onPrimary: const Color(0xFF06245C),
          primaryContainer: const Color(0xFF1B3F85),
          onPrimaryContainer: const Color(0xFFDCE8FF),
        ),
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

    final isLight = scheme.brightness == Brightness.light;
    // Açık temada beyaz kartlar öne çıksın diye sayfa zemini çok hafif mavidir.
    final background = isLight ? const Color(0xFFF4F7FD) : scheme.surface;
    final cardColor = isLight ? Colors.white : scheme.surfaceContainerLow;
    final base = ThemeData(brightness: scheme.brightness, fontFamily: fontFamily).textTheme;
    final text = base.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    final titleText = TextStyle(
      fontFamily: fontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
      color: scheme.onSurface,
    );
    const buttonText = TextStyle(fontFamily: fontFamily, fontSize: 15, fontWeight: FontWeight.w700);
    const sheetRadius = BorderRadius.vertical(top: Radius.circular(28));

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(letterSpacing: -0.5),
        headlineSmall: text.headlineSmall?.copyWith(letterSpacing: -0.4),
        titleLarge: text.titleLarge?.copyWith(letterSpacing: -0.3),
        titleMedium: text.titleMedium?.copyWith(letterSpacing: -0.1),
        bodyLarge: text.bodyLarge?.copyWith(letterSpacing: 0, height: 1.5),
        bodyMedium: text.bodyMedium?.copyWith(letterSpacing: 0, height: 1.45),
        bodySmall: text.bodySmall?.copyWith(letterSpacing: 0),
      ),
      scaffoldBackgroundColor: background,
      extensions: [statusColors, brandColors, chartColors],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: titleText,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.cardRadius)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        height: 70,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              size: 24,
              color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
            )),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardColor,
        indicatorColor: scheme.primaryContainer,
      ),
      filledButtonTheme:
          FilledButtonThemeData(style: FilledButton.styleFrom(shape: controlShape, textStyle: buttonText)),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: controlShape,
          textStyle: buttonText,
          side: BorderSide(color: scheme.primary.withValues(alpha: 0.4)),
        ),
      ),
      textButtonTheme:
          TextButtonThemeData(style: TextButton.styleFrom(textStyle: buttonText.copyWith(fontSize: 14))),
      chipTheme: ChipThemeData(
        backgroundColor: cardColor,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
        extendedTextStyle: buttonText,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 18),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: inputBorder(scheme.outlineVariant),
        enabledBorder: inputBorder(scheme.outlineVariant),
        focusedBorder: inputBorder(scheme.primary, 1.8),
        errorBorder: inputBorder(scheme.error),
        focusedErrorBorder: inputBorder(scheme.error, 1.8),
        errorMaxLines: 2,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: sheetRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
        titleTextStyle: titleText.copyWith(fontSize: 20),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: controlShape,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: 0.6), thickness: 1),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: controlShape),
    );
  }
}

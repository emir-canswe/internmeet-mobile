import 'package:flutter/material.dart';

/// Marka renkleri: giriş ekranlarının ve splash'in mavi başlık alanı – docs/05 §2.1.
/// Ekranlarda `Theme.of(context).extension<BrandColors>()!` ile alınır.
@immutable
class BrandColors extends ThemeExtension<BrandColors> {
  const BrandColors({required this.headerStart, required this.headerEnd, required this.onHeader});

  /// Başlık geçişinin koyu ve açık ucu. İkisinin üzerinde de beyaz yazı rahat okunur.
  final Color headerStart;
  final Color headerEnd;
  final Color onHeader;

  static const light = BrandColors(
    headerStart: Color(0xFF0A2F86),
    headerEnd: Color(0xFF1456D9),
    onHeader: Colors.white,
  );

  static const dark = BrandColors(
    headerStart: Color(0xFF071C4D),
    headerEnd: Color(0xFF0F3E9E),
    onHeader: Colors.white,
  );

  LinearGradient get headerGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [headerStart, headerEnd],
      );

  @override
  BrandColors copyWith({Color? headerStart, Color? headerEnd, Color? onHeader}) => BrandColors(
        headerStart: headerStart ?? this.headerStart,
        headerEnd: headerEnd ?? this.headerEnd,
        onHeader: onHeader ?? this.onHeader,
      );

  @override
  BrandColors lerp(BrandColors? other, double t) => other == null
      ? this
      : BrandColors(
          headerStart: Color.lerp(headerStart, other.headerStart, t)!,
          headerEnd: Color.lerp(headerEnd, other.headerEnd, t)!,
          onHeader: Color.lerp(onHeader, other.onHeader, t)!,
        );
}

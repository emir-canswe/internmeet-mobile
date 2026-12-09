import 'package:flutter/material.dart';

/// Durum renkleri – docs/05-ui-ux-guidelines.md §2.2.
/// Ekranlarda `Theme.of(context).extension<StatusColors>()!` ile alınır.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.pending,
    required this.reviewing,
    required this.interview,
    required this.success,
    required this.danger,
    required this.neutral,
    required this.draft,
  });

  final Color pending; // Gri – Beklemede
  final Color reviewing; // Mavi – İnceleniyor
  final Color interview; // Mor – Mülakat
  final Color success; // Yeşil – Kabul / Onaylı / Yayında
  final Color danger; // Kırmızı – Reddedildi
  final Color neutral; // Koyu gri – Geri çekildi / Kapalı
  final Color draft; // Turuncu – Taslak

  static const light = StatusColors(
    pending: Color(0xFF757575),
    reviewing: Color(0xFF1E88E5),
    interview: Color(0xFF8E24AA),
    success: Color(0xFF2E7D32),
    danger: Color(0xFFC62828),
    neutral: Color(0xFF424242),
    draft: Color(0xFFEF6C00),
  );

  static const dark = StatusColors(
    pending: Color(0xFFBDBDBD),
    reviewing: Color(0xFF64B5F6),
    interview: Color(0xFFCE93D8),
    success: Color(0xFF81C784),
    danger: Color(0xFFEF9A9A),
    neutral: Color(0xFF9E9E9E),
    draft: Color(0xFFFFB74D),
  );

  @override
  StatusColors copyWith({
    Color? pending,
    Color? reviewing,
    Color? interview,
    Color? success,
    Color? danger,
    Color? neutral,
    Color? draft,
  }) {
    return StatusColors(
      pending: pending ?? this.pending,
      reviewing: reviewing ?? this.reviewing,
      interview: interview ?? this.interview,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      neutral: neutral ?? this.neutral,
      draft: draft ?? this.draft,
    );
  }

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      pending: Color.lerp(pending, other.pending, t)!,
      reviewing: Color.lerp(reviewing, other.reviewing, t)!,
      interview: Color.lerp(interview, other.interview, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      draft: Color.lerp(draft, other.draft, t)!,
    );
  }
}

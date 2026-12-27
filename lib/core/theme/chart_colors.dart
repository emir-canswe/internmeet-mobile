import 'package:flutter/material.dart';

/// Grafik renkleri. Sıra değiştirilmez: yan yana gelen renkler renk körlüğünde de ayırt edilecek
/// şekilde seçildi. `Theme.of(context).extension<ChartColors>()!` ile alınır.
@immutable
class ChartColors extends ThemeExtension<ChartColors> {
  const ChartColors({required this.series, required this.other});

  /// Dilimlere sırayla verilir; ilk renk mavidir.
  final List<Color> series;

  /// "Diğer" dilimi.
  final Color other;

  static const light = ChartColors(
    series: [Color(0xFF257DE0), Color(0xFFF47230), Color(0xFF00B894), Color(0xFFF2A600), Color(0xFFEE7FAC)],
    other: Color(0xFF7485A8),
  );

  static const dark = ChartColors(
    series: [Color(0xFF338CED), Color(0xFFE76624), Color(0xFF00A888), Color(0xFFD28E05), Color(0xFFE24D8B)],
    other: Color(0xFF8E9099),
  );

  @override
  ChartColors copyWith({List<Color>? series, Color? other}) =>
      ChartColors(series: series ?? this.series, other: other ?? this.other);

  @override
  ChartColors lerp(ChartColors? other, double t) => other == null
      ? this
      : ChartColors(
          series: [
            for (var i = 0; i < series.length; i++) Color.lerp(series[i], other.series[i], t)!,
          ],
          other: Color.lerp(this.other, other.other, t)!,
        );
}

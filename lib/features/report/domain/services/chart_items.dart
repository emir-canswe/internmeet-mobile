import '../../../posting/domain/entities/posting.dart';
import '../entities/chart_item.dart';

/// Grafik verisini hazırlayan kurallar.
class ChartItems {
  const ChartItems._();

  static const otherLabel = 'Diğer';

  /// Pasta grafiği için: sıfırlar atılır, büyükten küçüğe dizilir, [max]'tan sonrası "Diğer"de toplanır.
  static List<ChartItem> largest(Iterable<ChartItem> items, {int max = 5}) {
    final sorted = _sorted(items);
    if (sorted.length <= max) return sorted;
    final rest = sorted.skip(max).fold(0, (sum, item) => sum + item.value);
    return [...sorted.take(max), ChartItem(otherLabel, rest)];
  }

  /// Çubuk grafiği için: en çok başvuru alan ilanlar. Hiç başvurusu olmayan ilan çizilmez.
  static List<ChartItem> mostApplied(
    Iterable<Posting> postings, {
    int max = 5,
    bool withCompany = false,
  }) =>
      _sorted([
        for (final posting in postings)
          ChartItem(
            withCompany ? '${posting.info.title} · ${posting.companyName}' : posting.info.title,
            posting.applicationCount,
          ),
      ]).take(max).toList();

  static List<ChartItem> _sorted(Iterable<ChartItem> items) =>
      items.where((item) => item.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
}

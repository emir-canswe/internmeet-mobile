import 'turkish_text.dart';

/// İlan aramasında kullanılan kelimeler (POST-R4, FR-SRCH-02).
///
/// Firestore'da "içinde geçiyor mu" araması olmadığı için kelimeler ilanla birlikte liste olarak saklanır.
/// İlan modülü ilanı yazarken, şirket modülü de şirket adı değişince kullanır; bu yüzden core'dadır.
class SearchKeywordBuilder {
  const SearchKeywordBuilder._();

  static final _separator = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// ("Flutter Stajyeri", "İnci Yazılım") → [flutter, stajyeri, inci, yazılım]
  static List<String> build(String title, String companyName) => wordsOf('$title $companyName');

  /// Aranan metin de aynı yöntemle kelimelere ayrılır; böylece iki taraf hep aynı biçimdedir.
  static List<String> wordsOf(String text) =>
      TurkishText.toLower(text).split(_separator).where((word) => word.isNotEmpty).toSet().toList();
}

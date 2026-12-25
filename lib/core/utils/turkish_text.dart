/// Türkçe harflere uygun karşılaştırma ve sıralama. Dart'ın hazır metotları İ/I/ı ayrımını ve
/// Türk alfabesinin sırasını (ç, ğ, ö, ş, ü) bilmez.
class TurkishText {
  const TurkishText._();

  static const _alphabet = 'abcçdefgğhıijklmnoöpqrsştuüvwxyz';
  static const _asciiPairs = {'ç': 'c', 'ğ': 'g', 'ö': 'o', 'ş': 's', 'ü': 'u'};

  static String toLower(String text) => text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

  /// "Aynı isim mi?" karşılaştırması: büyük/küçük harf, i/ı farkı ve fazla boşluklar yok sayılır.
  /// (i/ı farkı sayılsaydı "SQL SERVICES" ile "sql services" farklı görünürdü.)
  static String compareKey(String text) =>
      toLower(text).replaceAll('ı', 'i').trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Arama için: "sirnak" yazınca "Şırnak" da bulunur.
  static String searchKey(String text) =>
      compareKey(text).split('').map((char) => _asciiPairs[char] ?? char).join();

  static bool contains(String text, String query) => searchKey(text).contains(searchKey(query));

  /// Türk alfabesine göre sıralama.
  static int compare(String a, String b) {
    final left = toLower(a), right = toLower(b);
    for (var i = 0; i < left.length && i < right.length; i++) {
      final difference = _rank(left[i]) - _rank(right[i]);
      if (difference != 0) return difference;
    }
    return left.length - right.length;
  }

  /// Harf olmayanlar (boşluk, rakam, işaret) harflerden önce gelir.
  static int _rank(String char) {
    final index = _alphabet.indexOf(char);
    return index >= 0 ? 0x10000 + index : char.codeUnitAt(0);
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/utils/turkish_text.dart';

void main() {
  test('küçük harfe çevirirken İ→i, I→ı', () {
    expect(TurkishText.toLower('İSTANBUL IĞDIR'), 'istanbul ığdır');
  });

  test('aynı isim: büyük/küçük harf ve fazla boşluk fark etmez', () {
    expect(TurkishText.compareKey(' YAZILIM '), TurkishText.compareKey('yazılım'));
    expect(TurkishText.compareKey('SQL  SERVICES'), TurkishText.compareKey('sql services'));
    expect(TurkishText.compareKey('Finans'), isNot(TurkishText.compareKey('Kamu')));
  });

  test('arama Türkçe harf yazılmadan da bulur', () {
    expect(TurkishText.contains('Şırnak', 'sirnak'), isTrue);
    expect(TurkishText.contains('Çanakkale', 'ÇANAK'), isTrue);
    expect(TurkishText.contains('Ankara', ''), isTrue);
    expect(TurkishText.contains('Ankara', 'izmir'), isFalse);
  });

  test('sıralama Türk alfabesine göre', () {
    final names = ['Şırnak', 'Çorum', 'Iğdır', 'Zonguldak', 'İzmir', 'Sivas', 'Denizli', 'Adana', 'Van']
      ..sort(TurkishText.compare);
    expect(names, ['Adana', 'Çorum', 'Denizli', 'Iğdır', 'İzmir', 'Sivas', 'Şırnak', 'Van', 'Zonguldak']);
  });
}

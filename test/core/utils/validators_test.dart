import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/utils/validators.dart';

/// authentication.md §8.
void main() {
  test('şifre: en az 8 karakter, harf ve rakam (T-AUTH-05)', () {
    for (final invalid in [null, '', 'abc12', 'abcdefgh', '12345678']) {
      expect(Validators.newPassword(invalid), isNotNull, reason: '$invalid');
    }
    expect(Validators.newPassword('abcdefg1'), isNull);
    expect(Validators.newPassword('çğışöüı1'), isNull);
  });

  test('e-posta biçimi; baştaki ve sondaki boşluk sorun olmaz', () {
    for (final invalid in [null, '', 'ali', 'ali@', 'ali@test', 'a li@test.com', '@test.com']) {
      expect(Validators.email(invalid), isNotNull, reason: '$invalid');
    }
    expect(Validators.email(' ali@test.com '), isNull);
    expect(Validators.email('ali.veli+staj@uni.edu.tr'), isNull);
  });

  test('ad soyad 2-60 karakter', () {
    expect(Validators.fullName(' a '), isNotNull);
    expect(Validators.fullName('a' * 61), isNotNull);
    expect(Validators.fullName('Ece Su'), isNull);
  });

  test('şifre tekrarı aynı olmalı', () {
    expect(Validators.passwordRepeat('abcdefg1', 'abcdefg2'), 'Şifreler eşleşmiyor.');
    expect(Validators.passwordRepeat('abcdefg1', 'abcdefg1'), isNull);
  });
}

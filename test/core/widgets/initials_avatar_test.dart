import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/widgets/initials_avatar.dart';

void main() {
  test('ilk iki kelimenin baş harfi, Türkçe büyük harfle', () {
    expect(InitialsAvatar.initialsOf('Test Yazılım A.Ş.'), 'TY');
    expect(InitialsAvatar.initialsOf('ilke ışık'), 'İI');
    expect(InitialsAvatar.initialsOf('  Şok  '), 'Ş');
    expect(InitialsAvatar.initialsOf('   '), '?');
  });
}

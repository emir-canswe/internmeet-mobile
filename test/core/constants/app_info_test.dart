import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_info.dart';

void main() {
  test('Ayarlar\'da görünen sürüm pubspec.yaml ile aynı', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':').last.trim().split('+').first, AppInfo.version);
  });
}

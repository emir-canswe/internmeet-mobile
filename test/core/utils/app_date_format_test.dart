import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/utils/app_date_format.dart';

void main() {
  test('göreli zaman (05 S23)', () {
    final now = DateTime.now();
    String ago(Duration duration) => AppDateFormat.relative(now.subtract(duration));
    expect(ago(const Duration(seconds: 20)), 'Az önce');
    expect(ago(const Duration(minutes: -3)), 'Az önce'); // telefonun saati geri
    expect(ago(const Duration(minutes: 5)), '5 dakika önce');
    expect(ago(const Duration(hours: 2)), '2 saat önce');
    expect(ago(const Duration(days: 1)), '1 gün önce');
    expect(ago(const Duration(days: 6)), '6 gün önce');
    final old = now.subtract(const Duration(days: 7));
    expect(AppDateFormat.relative(old), AppDateFormat.date(old));
  });
}

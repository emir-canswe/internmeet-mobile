import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/localization/turkish_date_picker_localizations.dart';
import 'package:internmeet_mobile/core/utils/app_date_format.dart';

void main() {
  const localizations = TurkishDatePickerLocalizations();

  test('ay adları ve tarih biçimi Türkçe', () {
    expect(localizations.formatMonthYear(DateTime(2024, 9)), 'Eylül 2024');
    expect(localizations.formatCompactDate(DateTime(2024, 9, 5)), '05.09.2024');
    expect(localizations.formatMediumDate(DateTime(2024, 9, 5)), '5 Eylül Per');
  });

  test('elle yazılan tarih okunur, olmayan gün reddedilir', () {
    expect(localizations.parseCompactDate('05.09.2024'), DateTime(2024, 9, 5));
    for (final invalid in [null, '', '31.02.2024', '5 Eylül', '2024-09-05', '05.13.2024']) {
      expect(localizations.parseCompactDate(invalid), isNull, reason: '$invalid');
    }
  });

  test('tarih aralığı; bitiş yoksa devam ediyor', () {
    expect(AppDateFormat.period(DateTime(2022, 9), DateTime(2024, 6)), 'Eylül 2022 – Haziran 2024');
    expect(AppDateFormat.period(DateTime(2022, 9), null), 'Eylül 2022 – Devam ediyor');
  });
}

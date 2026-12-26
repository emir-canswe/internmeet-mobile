import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/utils/validators.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/cv_item.dart';
import 'package:internmeet_mobile/features/student_cv/domain/services/cv_validators.dart';

/// student-cv.md §8.
void main() {
  test('bitiş başlangıçtan önce olamaz, aynı gün olabilir (T-CV-04)', () {
    final start = DateTime(2024, 5, 10);
    expect(CvValidators.endDate(DateTime(2024, 5, 9), start: start), 'Bitiş, başlangıçtan önce olamaz.');
    expect(CvValidators.endDate(start, start: start), isNull);
    expect(CvValidators.endDate(null, start: start), isNull);

    final item = Experience(
      type: ExperienceType.job,
      title: 'Stajyer',
      organization: 'Test',
      startDate: start,
      endDate: DateTime(2024, 1, 1),
    );
    expect(CvValidators.item(item), 'Bitiş, başlangıçtan önce olamaz.');
  });

  test('başlangıç gelecekte olamaz, bugün olabilir', () {
    final today = DateTime(2026, 12, 26, 15);
    expect(CvValidators.pastDate(DateTime(2026, 12, 27), today: today), 'Tarih gelecekte olamaz.');
    expect(CvValidators.pastDate(DateTime(2026, 12, 26), today: today), isNull);
    expect(CvValidators.pastDate(null, today: today), isNotNull);
  });

  test('yaş 16-35; doğum günü gelmemişse yaş dolmamıştır', () {
    final today = DateTime(2026, 12, 26);
    String? check(int year, int month, int day) =>
        CvValidators.birthDate(DateTime(year, month, day), today: today);
    expect(check(2010, 12, 26), isNull); // bugün 16
    expect(check(2010, 12, 27), isNotNull); // yarın 16
    expect(check(1990, 12, 27), isNull); // 35, yarın 36
    expect(check(1990, 12, 26), isNotNull); // bugün 36
  });

  test('telefon 05 ile başlar, 11 hanedir; boşluklar sorun olmaz', () {
    for (final invalid in [null, '', '5551112233', '0555111223', '055511122334', '04551112233', '0555111223a']) {
      expect(CvValidators.phone(invalid), isNotNull, reason: '$invalid');
    }
    expect(CvValidators.phone('0555 111 22 33'), isNull);
    expect(CvValidators.normalizePhone('0555 111 22 33'), '05551112233');
  });

  test('GNO 0.00-4.00; boş bırakılabilir, virgül de olur', () {
    for (final invalid in ['4.01', '-1', 'abc', 'NaN']) {
      expect(CvValidators.gpa(invalid), isNotNull, reason: invalid);
    }
    for (final valid in [null, '', '0', '4.00', '3,25']) {
      expect(CvValidators.gpa(valid), isNull, reason: '$valid');
    }
    expect(CvValidators.parseGpa('3,25'), 3.25);
  });

  test('LinkedIn ve GitHub kendi alan adında olmalı', () {
    for (final valid in [null, '', 'linkedin.com/in/ali', 'https://www.linkedin.com/in/ali', 'http://tr.linkedin.com/in/ali']) {
      expect(CvValidators.linkedin(valid), isNull, reason: '$valid');
    }
    for (final invalid in ['ali', 'https://github.com/ali', 'https://sahtelinkedin.com/in/ali', 'ftp://linkedin.com/ali']) {
      expect(CvValidators.linkedin(invalid), isNotNull, reason: invalid);
    }
    expect(CvValidators.github('github.com/ali'), isNull);
    expect(CvValidators.github('https://github.com.sahte.net/ali'), isNotNull);
    expect(Validators.normalizeUrl(' github.com/ali '), 'https://github.com/ali');
    expect(Validators.url('javascript://x.y'), isNotNull);
  });

  test('hakkımda en fazla 500 karakter', () {
    expect(CvValidators.longText('a' * 500), isNull);
    expect(CvValidators.longText('a' * 501), isNotNull);
  });
}

import 'package:intl/intl.dart';

/// Ekranlarda kullanılan tarih biçimleri – docs/05 §1.
class AppDateFormat {
  const AppDateFormat._();

  static const months = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];

  static final _date = DateFormat('dd.MM.yyyy');
  static final _dateTime = DateFormat('dd.MM.yyyy HH:mm');

  /// 05.09.2024
  static String date(DateTime value) => _date.format(value);

  /// 05.09.2024 14:30
  static String dateTime(DateTime value) => _dateTime.format(value);

  /// "2 saat önce" (docs/05 S23). Bir haftadan eskiyse tarih yazılır.
  static String relative(DateTime value) {
    final now = DateTime.now();
    final passed = now.difference(value);
    if (passed.inMinutes < 1) return 'Az önce'; // telefonun saati geriyse fark eksi de çıkabilir
    if (passed.inHours < 1) return '${passed.inMinutes} dakika önce';
    if (passed.inDays < 1) return '${passed.inHours} saat önce';
    return passed.inDays < 7 ? '${passed.inDays} gün önce' : date(value);
  }

  /// Eylül 2024
  static String monthYear(DateTime value) => '${months[value.month - 1]} ${value.year}';

  /// Eylül 2022 – Haziran 2024; bitiş yoksa "Devam ediyor".
  static String period(DateTime start, DateTime? end) =>
      '${monthYear(start)} – ${end == null ? 'Devam ediyor' : monthYear(end)}';
}

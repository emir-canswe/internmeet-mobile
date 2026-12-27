import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../utils/app_date_format.dart';

/// Flutter'ın tarih ve saat seçicisi İngilizce gelir; burada yalnızca onun metinleri Türkçeye çevrilir.
class TurkishDatePickerLocalizations extends DefaultMaterialLocalizations {
  const TurkishDatePickerLocalizations();

  static const LocalizationsDelegate<MaterialLocalizations> delegate = _Delegate();

  static const _weekdays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  /// Takvim başlıkları pazardan başlayarak verilir; hafta pazartesi başlar.
  @override
  List<String> get narrowWeekdays => const ['P', 'P', 'S', 'Ç', 'P', 'C', 'C'];
  @override
  int get firstDayOfWeekIndex => 1;

  @override
  String formatMonthYear(DateTime date) => AppDateFormat.monthYear(date);
  @override
  String formatMediumDate(DateTime date) =>
      '${date.day} ${AppDateFormat.months[date.month - 1]} ${_weekdays[date.weekday - 1]}';
  @override
  String formatFullDate(DateTime date) =>
      '${date.day} ${AppDateFormat.months[date.month - 1]} ${date.year} ${_weekdays[date.weekday - 1]}';
  @override
  String formatShortDate(DateTime date) => formatFullDate(date);
  @override
  String formatCompactDate(DateTime date) => AppDateFormat.date(date);

  /// Elle yazılan "05.09.2024" biçimini okur; geçersiz tarihte null döner.
  @override
  DateTime? parseCompactDate(String? inputString) {
    final parts = (inputString ?? '').trim().split(RegExp('[./]')).map(int.tryParse).toList();
    if (parts.length != 3 || parts.contains(null)) return null;
    final date = DateTime(parts[2]!, parts[1]!, parts[0]!);
    return date.day == parts[0] && date.month == parts[1] ? date : null;
  }

  @override
  String get dateSeparator => '.';
  @override
  String get dateHelpText => 'gg.aa.yyyy';
  @override
  String get dateInputLabel => 'Tarih yazın';
  @override
  String get invalidDateFormatLabel => 'Geçersiz tarih.';
  @override
  String get dateOutOfRangeLabel => 'Bu tarih seçilemez.';
  @override
  String get okButtonLabel => 'Tamam';
  @override
  String get cancelButtonLabel => 'Vazgeç';
  @override
  String get currentDateLabel => 'Bugün';
  @override
  String get selectedDateLabel => 'Seçili';
  @override
  String get selectYearSemanticsLabel => 'Yıl seç';
  @override
  String get nextMonthTooltip => 'Sonraki ay';
  @override
  String get previousMonthTooltip => 'Önceki ay';
  @override
  String get inputDateModeButtonLabel => 'Elle yaz';
  @override
  String get calendarModeButtonLabel => 'Takvime dön';

  // Saat seçici
  @override
  String get timePickerHourLabel => 'Saat';
  @override
  String get timePickerMinuteLabel => 'Dakika';
  @override
  String get invalidTimeLabel => 'Geçersiz saat.';
  @override
  String get inputTimeModeButtonLabel => 'Elle yaz';
  @override
  String get dialModeButtonLabel => 'Kadrana dön';
}

class _Delegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture<MaterialLocalizations>(const TurkishDatePickerLocalizations());
  @override
  bool shouldReload(_Delegate old) => false;
}

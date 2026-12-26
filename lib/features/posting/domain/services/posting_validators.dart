import '../entities/posting_info.dart';

/// İlan doğrulama kuralları – docs/modules/internship-posting.md §8. Form ve use case'ler kullanır.
/// Hata yoksa null, varsa Türkçe mesaj döner.
class PostingValidators {
  const PostingValidators._();

  static const maxDescriptionLength = 3000;
  static const maxQuota = 100;

  static String? title(String? value) => _length(value, 'Başlık', min: 5, max: 100);
  static String? description(String? value) => _length(value, 'Açıklama', min: 50, max: maxDescriptionLength);
  static String? durationWeeks(String? value) => _number(value, 'Süre', min: 2, max: 52, unit: ' hafta');

  /// [acceptedCount]: ilana kabul edilmiş öğrenci sayısı; kontenjan bunun altına inemez (POST-R8).
  static String? quota(String? value, {int acceptedCount = 0}) {
    final error = _number(value, 'Kontenjan', min: 1, max: maxQuota);
    if (error != null) return error;
    return int.parse(value!.trim()) < acceptedCount
        ? 'Kontenjan, kabul edilen öğrenci sayısından ($acceptedCount) az olamaz.'
        : null;
  }

  /// Son başvuru günü yarından başlar, en fazla 6 ay ileri olabilir. Yayındaki ilanın süresi henüz
  /// dolmadıysa eski tarihi [current] olduğu gibi kalabilir (ör. son gün açıklama düzeltilirken).
  static String? deadline(DateTime? value, {DateTime? current, DateTime? now}) {
    final today = now ?? DateTime.now();
    if (value == null) return 'Son başvuru tarihini seçin.';
    if (value == current && value.isAfter(today)) return null;
    if (value.isBefore(firstDeadline(today))) return 'Son başvuru tarihi bugünden sonra olmalıdır.';
    return value.isAfter(endOfDay(lastDeadline(today))) ? 'Son başvuru tarihi en fazla 6 ay sonra olabilir.' : null;
  }

  static DateTime firstDeadline(DateTime now) => DateTime(now.year, now.month, now.day + 1);

  /// 6 ay sonraki ay daha kısaysa ayın son günü (31 Ağustos + 6 ay = 28 Şubat).
  static DateTime lastDeadline(DateTime now) {
    final lastDayOfMonth = DateTime(now.year, now.month + 7, 0).day;
    return DateTime(now.year, now.month + 6, now.day > lastDayOfMonth ? lastDayOfMonth : now.day);
  }

  /// Seçilen günün tamamı başvuruya açık kalsın diye günün son saniyesi saklanır.
  static DateTime endOfDay(DateTime day) => DateTime(day.year, day.month, day.day, 23, 59, 59);

  static String? info(PostingInfo info, {int acceptedCount = 0, DateTime? currentDeadline, DateTime? now}) =>
      title(info.title) ??
      description(info.description) ??
      (info.sectorId.isEmpty ? 'Sektör seçin.' : null) ??
      (info.cityId.isEmpty ? 'Şehir seçin.' : null) ??
      durationWeeks('${info.durationWeeks}') ??
      quota('${info.quota}', acceptedCount: acceptedCount) ??
      deadline(info.deadline, current: currentDeadline, now: now);

  static String? _length(String? value, String label, {required int min, required int max}) {
    final length = (value ?? '').trim().length;
    return length < min || length > max ? '$label $min-$max karakter olmalıdır.' : null;
  }

  static String? _number(String? value, String label, {required int min, required int max, String unit = ''}) {
    final number = int.tryParse((value ?? '').trim());
    return number == null || number < min || number > max ? '$label $min-$max$unit arasında olmalıdır.' : null;
  }
}

import '../../../../core/utils/validators.dart';
import '../entities/interview_info.dart';
import '../entities/interview_type.dart';

/// Mülakat doğrulama kuralları – docs/modules/interview.md §6 ve §8. Hata yoksa null döner.
class InterviewValidators {
  const InterviewValidators._();

  static const minDuration = 15;
  static const maxDuration = 180;
  static const maxLocationLength = 300;
  static const maxNoteLength = 500;
  static const maxEvaluationLength = 1000;

  static String? scheduledAt(DateTime value) =>
      value.isAfter(DateTime.now()) ? null : 'Mülakat zamanı gelecekte olmalıdır.';

  static String? duration(int minutes) => minutes < minDuration || minutes > maxDuration
      ? 'Süre $minDuration-$maxDuration dakika olmalıdır.'
      : null;

  static String? meetingLink(String? value) =>
      Validators.emptyToNull(value) == null ? 'Toplantı linkini girin.' : Validators.url(value);

  static String? location(String? value) {
    final length = (value ?? '').trim().length;
    if (length == 0) return 'Mülakat adresini girin.';
    return length > maxLocationLength ? 'Adres en fazla $maxLocationLength karakter olabilir.' : null;
  }

  static String? note(String? value) =>
      (value ?? '').trim().length > maxNoteLength ? 'Not en fazla $maxNoteLength karakter olabilir.' : null;

  static String? evaluation(String? value) => (value ?? '').trim().length > maxEvaluationLength
      ? 'Değerlendirme en fazla $maxEvaluationLength karakter olabilir.'
      : null;

  /// Bütün alanlar; ilk hatayı döner.
  static String? all(InterviewInfo info) =>
      scheduledAt(info.scheduledAt) ??
      duration(info.durationMinutes) ??
      switch (info.type) {
        InterviewType.online => meetingLink(info.meetingLink),
        InterviewType.onsite => location(info.location),
      } ??
      note(info.note);
}

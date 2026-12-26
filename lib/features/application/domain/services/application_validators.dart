/// Başvuru doğrulama kuralları – docs/modules/application.md §8. Hata yoksa null döner.
class ApplicationValidators {
  const ApplicationValidators._();

  static const maxCoverLetterLength = 1000;
  static const maxNoteLength = 1000;

  static String? coverLetter(String? value) => (value ?? '').trim().length > maxCoverLetterLength
      ? 'Ön yazı en fazla $maxCoverLetterLength karakter olabilir.'
      : null;

  static String? rejectionNote(String? value) {
    final length = (value ?? '').trim().length;
    if (length == 0) return 'Reddetme gerekçesi girin.';
    return length > maxNoteLength ? 'Gerekçe en fazla $maxNoteLength karakter olabilir.' : null;
  }
}

/// Form doğrulama kuralları – docs/modules/authentication.md §8 (NFR-06).
/// Hata yoksa null, varsa alanın altında gösterilecek Türkçe mesaj döner.
class Validators {
  const Validators._();

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _letter = RegExp(r'[a-zA-ZçğıöşüÇĞİÖŞÜ]');
  static final _digit = RegExp(r'[0-9]');
  static final _space = RegExp(r'\s');

  static String? fullName(String? value) {
    final length = (value ?? '').trim().length;
    return length < 2 || length > 60 ? 'Ad soyad 2-60 karakter olmalıdır.' : null;
  }

  static String? email(String? value) =>
      _email.hasMatch((value ?? '').trim()) ? null : 'Geçerli bir e-posta adresi girin.';

  /// Yeni şifre kuralı (FR-AUTH-02).
  static String? newPassword(String? value) {
    final v = value ?? '';
    final valid = v.length >= 8 && _letter.hasMatch(v) && _digit.hasMatch(v);
    return valid ? null : 'Şifre en az 8 karakter, harf ve rakam içermelidir.';
  }

  /// Girişte yalnızca boş mu diye bakılır; şifrenin doğruluğunu Firebase kontrol eder.
  static String? requiredPassword(String? value) => (value ?? '').isEmpty ? 'Şifrenizi girin.' : null;

  static String? passwordRepeat(String? value, String password) =>
      value == password ? null : 'Şifreler eşleşmiyor.';

  /// İsteğe bağlı bağlantı; boşsa geçerlidir. [domain] verilirse o alan adında olmalıdır.
  static bool isUrl(String? value, {String? domain}) {
    final text = normalizeUrl(value);
    if (text == null) return true;
    final uri = Uri.tryParse(text);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http')) || text.contains(_space)) return false;
    final host = uri.host.toLowerCase();
    return domain == null ? host.contains('.') : host == domain || host.endsWith('.$domain');
  }

  static String? url(String? value) => isUrl(value) ? null : 'Geçerli bir bağlantı girin.';

  /// Boş metin yerine null kaydedilir.
  static String? emptyToNull(String? value) => (value ?? '').trim().isEmpty ? null : value!.trim();

  /// "github.com/ali" yazılırsa başına https:// eklenir.
  static String? normalizeUrl(String? value) {
    final text = emptyToNull(value);
    return text == null || text.contains('://') ? text : 'https://$text';
  }
}

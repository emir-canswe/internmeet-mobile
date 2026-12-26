import '../../../../core/utils/validators.dart';
import '../entities/cv_item.dart';
import '../entities/student_profile.dart';

/// CV doğrulama kuralları – docs/modules/student-cv.md §8. Hem formlar hem use case'ler kullanır.
/// Hata yoksa null, varsa Türkçe mesaj döner.
class CvValidators {
  const CvValidators._();

  static const maxNameLength = 100;
  static const maxTextLength = 500;
  static const minAge = 16;
  static const maxAge = 35;
  static const maxGrade = 6;

  static final _phone = RegExp(r'^05\d{9}$');
  static final _space = RegExp(r'\s');

  // ---------- Tek alan kuralları ----------

  /// Zorunlu kısa metin; [label] mesajda geçer (ör. "Okul adı").
  static String? name(String? value, String label) {
    final length = (value ?? '').trim().length;
    return length < 1 || length > maxNameLength ? '$label 1-$maxNameLength karakter olmalıdır.' : null;
  }

  static String? longText(String? value) =>
      (value ?? '').trim().length > maxTextLength ? 'En fazla $maxTextLength karakter yazılabilir.' : null;

  static String? phone(String? value) =>
      _phone.hasMatch(normalizePhone(value)) ? null : 'Telefon 05 ile başlayan 11 hane olmalıdır.';

  static String? gpa(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    return _gpaInRange(parseGpa(value)) ? null : 'Not ortalaması 0.00 - 4.00 arasında olmalıdır.';
  }

  static String? birthDate(DateTime? value, {DateTime? today}) {
    if (value == null) return 'Doğum tarihinizi seçin.';
    final now = today ?? DateTime.now();
    final hadBirthday = now.month > value.month || (now.month == value.month && now.day >= value.day);
    final age = now.year - value.year - (hadBirthday ? 0 : 1);
    return age < minAge || age > maxAge ? 'Yaşınız $minAge-$maxAge arasında olmalıdır.' : null;
  }

  /// Başlangıç ve veriliş tarihleri: zorunlu, gelecekte olamaz.
  static String? pastDate(DateTime? value, {DateTime? today}) {
    if (value == null) return 'Tarih seçin.';
    return value.isAfter(today ?? DateTime.now()) ? 'Tarih gelecekte olamaz.' : null;
  }

  static String? endDate(DateTime? end, {required DateTime? start}) =>
      end != null && start != null && end.isBefore(start) ? 'Bitiş, başlangıçtan önce olamaz.' : null;

  static String? url(String? value) => _isUrl(value) ? null : 'Geçerli bir bağlantı girin.';
  static String? linkedin(String? value) =>
      _isUrl(value, domain: 'linkedin.com') ? null : 'Geçerli bir LinkedIn bağlantısı girin.';
  static String? github(String? value) =>
      _isUrl(value, domain: 'github.com') ? null : 'Geçerli bir GitHub bağlantısı girin.';

  // ---------- Yazılanı kayda hazırlama ----------

  static String normalizePhone(String? value) => (value ?? '').replaceAll(_space, '');

  /// Türkçe klavyede ondalık ayıracı virgüldür: "3,25" de kabul edilir.
  static double? parseGpa(String? value) => double.tryParse((value ?? '').trim().replaceAll(',', '.'));

  /// Boş metin yerine null kaydedilir.
  static String? emptyToNull(String? value) => (value ?? '').trim().isEmpty ? null : value!.trim();

  /// "github.com/ali" yazılırsa başına https:// eklenir.
  static String? normalizeUrl(String? value) {
    final text = emptyToNull(value);
    return text == null || text.contains('://') ? text : 'https://$text';
  }

  // ---------- Kaydın tamamı (use case'ler) ----------

  static String? profile(StudentProfile p) =>
      Validators.fullName(p.fullName) ??
      phone(p.phone) ??
      birthDate(p.birthDate) ??
      (p.cityId.isEmpty ? 'Şehir seçin.' : null) ??
      (p.universityId.isEmpty ? 'Üniversite seçin.' : null) ??
      name(p.department, 'Bölüm') ??
      (p.grade < 1 || p.grade > maxGrade ? 'Sınıf seçin.' : null) ??
      _optionalGpa(p.gpa) ??
      longText(p.about) ??
      linkedin(p.linkedinUrl) ??
      github(p.githubUrl);

  static String? item(CvItem item) => switch (item) {
        Education() => name(item.schoolName, 'Okul adı') ??
            name(item.department, 'Bölüm') ??
            pastDate(item.startDate) ??
            endDate(item.endDate, start: item.startDate) ??
            _optionalGpa(item.gpa),
        Experience() => name(item.title, 'Pozisyon / proje adı') ??
            name(item.organization, 'Kurum adı') ??
            pastDate(item.startDate) ??
            endDate(item.endDate, start: item.startDate) ??
            longText(item.description),
        StudentSkill() => item.skillId.isEmpty ? 'Yetenek seçin.' : null,
        Certificate() => name(item.name, 'Sertifika adı') ??
            name(item.issuer, 'Veren kurum') ??
            pastDate(item.issueDate) ??
            url(item.credentialUrl),
        StudentLanguage() => name(item.language, 'Dil'),
      };

  static String? _optionalGpa(double? value) => value == null ? null : gpa('$value');

  static bool _gpaInRange(double? value) => value != null && value >= 0 && value <= 4;

  /// Bağlantılar zorunlu değildir; boşsa geçerlidir.
  static bool _isUrl(String? value, {String? domain}) {
    final text = normalizeUrl(value);
    if (text == null) return true;
    final uri = Uri.tryParse(text);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http')) || text.contains(_space)) return false;
    final host = uri.host.toLowerCase();
    return domain == null ? host.contains('.') : host == domain || host.endsWith('.$domain');
  }
}

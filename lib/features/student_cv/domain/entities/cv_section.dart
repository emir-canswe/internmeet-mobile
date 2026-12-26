/// CV'nin bölümleri. [path], S10 adresindeki `:section` değeridir (`/profile/cv/education`).
enum CvSection {
  personal('personal', 'Kişisel Bilgiler'),
  education('education', 'Eğitim'),
  experience('experience', 'Deneyim'),
  skill('skill', 'Yetenekler'),
  certificate('certificate', 'Sertifikalar'),
  language('language', 'Diller');

  const CvSection(this.path, this.title);

  final String path;
  final String title;

  /// Birden çok kayıt tutulan bölümler; kişisel bilgiler tek kayıttır.
  static const itemSections = [education, experience, skill, certificate, language];

  /// Tanınmayan adres için null döner.
  static CvSection? fromPath(String? path) => values.where((section) => section.path == path).firstOrNull;
}

/// Uygulama rolleri – docs/06-authentication-authorization.md §2.
enum AppRole {
  admin('admin', 'Admin'),
  careerCenter('career_center', 'Kariyer Merkezi'),
  company('company', 'Şirket Yetkilisi'),
  student('student', 'Öğrenci'),
  guest('guest', 'Misafir');

  const AppRole(this.code, this.displayName);

  /// Firestore'da `users.role` alanında tutulan değer.
  final String code;

  /// Kullanıcıya gösterilen Türkçe ad.
  final String displayName;

  /// Bilinmeyen kod gelirse güvenli varsayılan olarak [AppRole.guest] döner.
  static AppRole fromCode(String? code) => AppRole.values.firstWhere(
        (r) => r.code == code,
        orElse: () => AppRole.guest,
      );

  /// Bir hesaba verilebilen roller; misafir, giriş yapmamış ziyaretçidir (FR-ADM-02).
  static const assignable = [AppRole.student, AppRole.company, AppRole.careerCenter, AppRole.admin];

  /// Kayıt ekranında seçilebilen roller (FR-AUTH-01).
  static const selfRegisterable = [AppRole.student, AppRole.company];
}

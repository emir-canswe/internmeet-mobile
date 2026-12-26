/// Şirketin onay durumu – docs/04 §3.10 (FR-COMP-02).
enum CompanyStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const CompanyStatus(this.code);

  /// Firestore'da saklanan değer.
  final String code;

  /// Tanınmayan kod onaysız sayılır.
  static CompanyStatus fromCode(String? code) =>
      values.firstWhere((status) => status.code == code, orElse: () => pending);
}

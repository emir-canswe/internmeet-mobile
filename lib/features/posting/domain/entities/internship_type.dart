/// Staj türü – docs/04 §3.12.
enum InternshipType {
  mandatory('mandatory', 'Zorunlu staj'),
  voluntary('voluntary', 'Gönüllü staj');

  const InternshipType(this.code, this.displayName);

  /// Firestore'da saklanan değer.
  final String code;
  final String displayName;

  static InternshipType fromCode(String? code) =>
      values.firstWhere((type) => type.code == code, orElse: () => voluntary);
}

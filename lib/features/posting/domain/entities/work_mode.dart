/// Çalışma şekli – docs/04 §3.12.
enum WorkMode {
  onsite('onsite', 'Ofiste'),
  remote('remote', 'Uzaktan'),
  hybrid('hybrid', 'Hibrit');

  const WorkMode(this.code, this.displayName);

  /// Firestore'da saklanan değer.
  final String code;
  final String displayName;

  static WorkMode fromCode(String? code) =>
      values.firstWhere((mode) => mode.code == code, orElse: () => onsite);
}

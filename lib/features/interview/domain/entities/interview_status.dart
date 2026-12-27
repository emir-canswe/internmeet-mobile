/// Mülakatın durumu – docs/04 §3.15. Yalnızca planlanmış mülakat değiştirilebilir.
enum InterviewStatus {
  scheduled('scheduled'),
  completed('completed'),
  cancelled('cancelled');

  const InterviewStatus(this.code);

  /// Firestore'da saklanan değer.
  final String code;

  /// Tanınmayan kod, üzerinde işlem yapılamayan durum sayılır.
  static InterviewStatus fromCode(String? code) =>
      values.firstWhere((status) => status.code == code, orElse: () => cancelled);
}

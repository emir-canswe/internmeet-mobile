/// Mülakat türü – docs/04 §3.15.
enum InterviewType {
  online('online', 'Online'),
  onsite('onsite', 'Yüz yüze');

  const InterviewType(this.code, this.displayName);

  /// Firestore'da saklanan değer.
  final String code;
  final String displayName;

  static InterviewType fromCode(String? code) =>
      values.firstWhere((type) => type.code == code, orElse: () => online);
}

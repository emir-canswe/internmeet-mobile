/// Mülakatın sonucu (FR-INT-04). Başvurunun durumunu değiştirmez (INT-R7).
enum InterviewResult {
  positive('positive', 'Olumlu'),
  negative('negative', 'Olumsuz');

  const InterviewResult(this.code, this.displayName);

  /// Firestore'da saklanan değer.
  final String code;
  final String displayName;

  /// Sonuç girilmemişse null.
  static InterviewResult? fromCode(String? code) =>
      values.where((result) => result.code == code).firstOrNull;
}

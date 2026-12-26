import '../../../../core/constants/status_labels.dart';

/// Başvurunun durumu – docs/04 §3.13. Geçiş kuralları `ApplicationStatusPolicy`'dedir.
enum ApplicationStatus {
  pending('pending'),
  reviewing('reviewing'),
  interview('interview'),
  accepted('accepted'),
  rejected('rejected'),
  withdrawn('withdrawn');

  const ApplicationStatus(this.code);

  /// Firestore'da saklanan değer.
  final String code;

  String get displayName => StatusLabels.of(code);

  /// Tanınmayan kod, üzerinde işlem yapılamayan son durum sayılır.
  static ApplicationStatus fromCode(String? code) =>
      values.firstWhere((status) => status.code == code, orElse: () => withdrawn);
}

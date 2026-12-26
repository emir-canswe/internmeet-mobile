import '../entities/application_status.dart';

/// Kim, hangi durumdan hangisine geçebilir? – docs/06 §3.1 (DB-05, FR-APP-06).
///
/// Ekrandaki butonlar da kaydetme kontrolü de buradan okur; aynı tablo `firestore.rules`'da da vardır.
class ApplicationStatusPolicy {
  const ApplicationStatusPolicy._();

  static const _companyTransitions = {
    ApplicationStatus.pending: {ApplicationStatus.reviewing, ApplicationStatus.rejected},
    ApplicationStatus.reviewing: {
      ApplicationStatus.interview,
      ApplicationStatus.accepted,
      ApplicationStatus.rejected,
    },
    ApplicationStatus.interview: {ApplicationStatus.accepted, ApplicationStatus.rejected},
  };

  static bool canCompanyChange(ApplicationStatus from, ApplicationStatus to) =>
      _companyTransitions[from]?.contains(to) ?? false;

  /// Öğrenci yalnızca sonuçlanmamış başvurusunu geri çekebilir (FR-APP-04).
  static bool canStudentWithdraw(ApplicationStatus status) => !isFinal(status);

  /// Son durumlardan sonra hiçbir işlem yapılamaz (APP-R1).
  static bool isFinal(ApplicationStatus status) => !_companyTransitions.containsKey(status);
}

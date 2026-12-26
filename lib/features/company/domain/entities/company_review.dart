import '../../../../core/constants/app_role.dart';
import 'company.dart';
import 'company_status.dart';

/// Kariyer merkezinin kararı (COMP-R4, COMP-R5).
class CompanyReview {
  const CompanyReview.approve({required this.company, required this.reviewerId, required this.reviewerRole})
      : rejectionReason = null;

  const CompanyReview.reject({
    required this.company,
    required this.reviewerId,
    required this.reviewerRole,
    required String reason,
  }) : rejectionReason = reason;

  final Company company;
  final String reviewerId;
  final AppRole reviewerRole;

  /// Onayda null.
  final String? rejectionReason;

  CompanyStatus get newStatus => rejectionReason == null ? CompanyStatus.approved : CompanyStatus.rejected;
}

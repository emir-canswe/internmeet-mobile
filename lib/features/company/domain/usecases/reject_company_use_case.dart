import '../../../../core/constants/app_role.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/company.dart';
import '../entities/company_review.dart';
import '../repositories/company_repository.dart';
import '../services/company_validators.dart';

class RejectCompanyParams {
  const RejectCompanyParams({
    required this.company,
    required this.reviewerId,
    required this.reviewerRole,
    required this.reason,
  });

  final Company company;
  final String reviewerId;
  final AppRole reviewerRole;
  final String reason;
}

/// Bekleyen şirketi gerekçesiyle reddeder (FR-CAR-02, COMP-R5).
class RejectCompanyUseCase implements UseCase<void, RejectCompanyParams> {
  const RejectCompanyUseCase(this._repository);
  final CompanyRepository _repository;

  @override
  Future<Result<void>> call(RejectCompanyParams params) async {
    final error = CompanyValidators.rejectionReason(params.reason);
    if (error != null) return Error(ValidationFailure(error));
    return _repository.review(CompanyReview.reject(
      company: params.company,
      reviewerId: params.reviewerId,
      reviewerRole: params.reviewerRole,
      reason: params.reason.trim(),
    ));
  }
}

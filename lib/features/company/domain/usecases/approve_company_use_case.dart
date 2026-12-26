import '../../../../core/constants/app_role.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/company.dart';
import '../entities/company_review.dart';
import '../repositories/company_repository.dart';

class ApproveCompanyParams {
  const ApproveCompanyParams({required this.company, required this.reviewerId, required this.reviewerRole});
  final Company company;
  final String reviewerId;
  final AppRole reviewerRole;
}

/// Bekleyen şirketi onaylar (FR-CAR-02, COMP-R4).
class ApproveCompanyUseCase implements UseCase<void, ApproveCompanyParams> {
  const ApproveCompanyUseCase(this._repository);
  final CompanyRepository _repository;

  @override
  Future<Result<void>> call(ApproveCompanyParams params) => _repository.review(CompanyReview.approve(
        company: params.company,
        reviewerId: params.reviewerId,
        reviewerRole: params.reviewerRole,
      ));
}

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/company.dart';
import '../entities/company_info.dart';
import '../repositories/company_repository.dart';
import '../services/company_validators.dart';

class UpdateCompanyParams {
  const UpdateCompanyParams({required this.company, required this.info});

  /// Şirketin kayıtlı hali.
  final Company company;
  final CompanyInfo info;
}

/// Şirket bilgilerini günceller; reddedilmişse yeniden onaya gönderir (FR-COMP-03, COMP-R6).
class UpdateCompanyUseCase implements UseCase<void, UpdateCompanyParams> {
  const UpdateCompanyUseCase(this._repository);
  final CompanyRepository _repository;

  @override
  Future<Result<void>> call(UpdateCompanyParams params) async {
    final error = CompanyValidators.info(params.info);
    if (error != null) return Error(ValidationFailure(error));
    return _repository.update(params.company, params.info);
  }
}

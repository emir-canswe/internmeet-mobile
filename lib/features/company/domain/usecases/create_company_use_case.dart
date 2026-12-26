import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/company_info.dart';
import '../repositories/company_repository.dart';
import '../services/company_validators.dart';

class CreateCompanyParams {
  const CreateCompanyParams({
    required this.ownerId,
    required this.currentCompanyId,
    required this.memberTitle,
    required this.info,
  });

  final String ownerId;

  /// Kullanıcının bağlı olduğu şirket; yoksa null.
  final String? currentCompanyId;

  /// Yetkilinin unvanı (ör. "İK Uzmanı").
  final String memberTitle;
  final CompanyInfo info;
}

/// Şirketi `pending` durumunda oluşturur (FR-COMP-01, FR-COMP-02).
class CreateCompanyUseCase implements UseCase<void, CreateCompanyParams> {
  const CreateCompanyUseCase(this._repository);
  final CompanyRepository _repository;

  @override
  Future<Result<void>> call(CreateCompanyParams params) async {
    // COMP-R2
    if (params.currentCompanyId != null) {
      return const Error(ValidationFailure('Hesabınız zaten bir şirkete bağlı.'));
    }
    final error = CompanyValidators.info(params.info) ?? CompanyValidators.memberTitle(params.memberTitle);
    if (error != null) return Error(ValidationFailure(error));
    return _repository.create(ownerId: params.ownerId, memberTitle: params.memberTitle, info: params.info);
  }
}

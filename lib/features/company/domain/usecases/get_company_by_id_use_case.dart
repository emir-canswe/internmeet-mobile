import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/company.dart';
import '../repositories/company_repository.dart';

/// Herkese açık şirket sayfası (FR-COMP-05).
class GetCompanyByIdUseCase implements UseCase<Company, String> {
  const GetCompanyByIdUseCase(this._repository);
  final CompanyRepository _repository;

  @override
  Future<Result<Company>> call(String companyId) async {
    final result = await _repository.getById(companyId);
    return switch (result) {
      // Güvenlik kuralı onaysız ve olmayan şirkette aynı hatayı verir; ziyaretçiye "yetkiniz yok" demek yanıltır.
      Error(failure: PermissionFailure()) => const Error(NotFoundFailure('Şirket bulunamadı veya henüz onaylanmadı.')),
      _ => result,
    };
  }
}

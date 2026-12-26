import '../../../../core/utils/result.dart';
import '../entities/company.dart';
import '../entities/company_info.dart';
import '../entities/company_review.dart';
import '../entities/company_status.dart';

abstract interface class CompanyRepository {
  /// Şirket, yetkili kaydı ve kullanıcının `companyId` alanını tek işlemde yazar (COMP-R1).
  Future<Result<void>> create({required String ownerId, required String memberTitle, required CompanyInfo info});

  /// Bilgileri günceller. Reddedilmiş şirket yeniden onaya gider (COMP-R6); değişen ad, sektör ve şehir
  /// ilanlardaki kopyalara da yazılır (COMP-R7).
  Future<Result<void>> update(Company company, CompanyInfo info);

  Stream<Company> watchById(String companyId);

  Future<Result<Company>> getById(String companyId);

  /// Eskiden yeniye en fazla [limit] şirket.
  Stream<List<Company>> watchByStatus(CompanyStatus status, {required int limit});

  /// Karar + şirket sahibine bildirim + işlem kaydı tek işlemde yazılır (COMP-R4, COMP-R5).
  Future<Result<void>> review(CompanyReview review);
}

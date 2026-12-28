import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/provider_cache.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/company_status.dart';
import '../../domain/usecases/approve_company_use_case.dart';
import '../../domain/usecases/create_company_use_case.dart';
import '../../domain/usecases/get_company_by_id_use_case.dart';
import '../../domain/usecases/reject_company_use_case.dart';
import '../../domain/usecases/update_company_use_case.dart';
import '../../domain/usecases/watch_companies_by_status_use_case.dart';
import '../../domain/usecases/watch_my_company_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final createCompanyUseCaseProvider = Provider<CreateCompanyUseCase>((ref) => sl());
final updateCompanyUseCaseProvider = Provider<UpdateCompanyUseCase>((ref) => sl());
final watchMyCompanyUseCaseProvider = Provider<WatchMyCompanyUseCase>((ref) => sl());
final getCompanyByIdUseCaseProvider = Provider<GetCompanyByIdUseCase>((ref) => sl());
final watchCompaniesByStatusUseCaseProvider = Provider<WatchCompaniesByStatusUseCase>((ref) => sl());
final approveCompanyUseCaseProvider = Provider<ApproveCompanyUseCase>((ref) => sl());
final rejectCompanyUseCaseProvider = Provider<RejectCompanyUseCase>((ref) => sl());

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? _noRetry(int retryCount, Object error) => null;

/// Giriş yapan yetkilinin şirketi, canlı. Henüz şirket oluşturmadıysa null.
final myCompanyProvider = StreamProvider.autoDispose<Company?>((ref) {
  final companyId = ref.watch(currentUserProvider.select((user) => user.value?.companyId));
  if (companyId == null) return Stream.value(null);
  return ref.cached(ref.watch(watchMyCompanyUseCaseProvider)(companyId));
}, retry: _noRetry);

/// Herkese açık şirket sayfasının verisi.
final companyByIdProvider = FutureProvider.autoDispose.family<Company, String>((ref, companyId) async {
  final result = await ref.watch(getCompanyByIdUseCaseProvider)(companyId);
  return result.when(success: (company) => company, failure: (failure) => throw failure);
}, retry: _noRetry);

/// Onay ekranında o an gösterilen kayıt sayısı; "Daha fazla göster" ile artar (NFR-05).
final companyListLimitProvider =
    NotifierProvider.autoDispose.family<CompanyListLimit, int, CompanyStatus>((_) => CompanyListLimit());

class CompanyListLimit extends Notifier<int> {
  static const pageSize = 20;

  @override
  int build() => pageSize;

  void showMore() => state += pageSize;
}

final companiesByStatusProvider =
    StreamProvider.autoDispose.family<List<Company>, CompanyStatus>((ref, status) {
  final limit = ref.watch(companyListLimitProvider(status));
  return ref.watch(watchCompaniesByStatusUseCaseProvider)(status, limit: limit);
}, retry: _noRetry);

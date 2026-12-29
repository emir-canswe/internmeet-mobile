import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/provider_cache.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../../../student_cv/domain/entities/student_cv.dart';
import '../../../student_cv/presentation/providers/cv_providers.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_detail.dart';
import '../../domain/usecases/apply_to_posting_use_case.dart';
import '../../domain/usecases/change_application_status_use_case.dart';
import '../../domain/usecases/watch_all_applications_use_case.dart';
import '../../domain/usecases/watch_application_detail_use_case.dart';
import '../../domain/usecases/watch_company_applications_use_case.dart';
import '../../domain/usecases/watch_my_applications_use_case.dart';
import '../../domain/usecases/withdraw_application_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final applyToPostingUseCaseProvider = Provider<ApplyToPostingUseCase>((ref) => sl());
final changeApplicationStatusUseCaseProvider = Provider<ChangeApplicationStatusUseCase>((ref) => sl());
final watchAllApplicationsUseCaseProvider = Provider<WatchAllApplicationsUseCase>((ref) => sl());
final watchApplicationDetailUseCaseProvider = Provider<WatchApplicationDetailUseCase>((ref) => sl());
final watchCompanyApplicationsUseCaseProvider = Provider<WatchCompanyApplicationsUseCase>((ref) => sl());
final watchMyApplicationsUseCaseProvider = Provider<WatchMyApplicationsUseCase>((ref) => sl());
final withdrawApplicationUseCaseProvider = Provider<WithdrawApplicationUseCase>((ref) => sl());

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? _noRetry(int retryCount, Object error) => null;

/// Giriş yapan öğrencinin başvuruları, canlı. Diğer rollerde boştur.
final myApplicationsProvider = StreamProvider.autoDispose<List<Application>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session.role != AppRole.student) return Stream.value(const []);
  return ref.cached(ref.watch(watchMyApplicationsUseCaseProvider)(session.userId!));
}, retry: _noRetry);

/// Başvuru ve durum geçmişi, canlı (S12, S19).
final applicationDetailProvider = StreamProvider.autoDispose.family<ApplicationDetail, String>(
    (ref, applicationId) => ref.watch(watchApplicationDetailUseCaseProvider)(applicationId),
    retry: _noRetry);

/// Şirketin (S19) ve kariyer merkezinin (S30) gördüğü öğrenci CV'si.
final applicantCvProvider = FutureProvider.autoDispose.family<StudentCv, String>((ref, studentId) async {
  final result = await ref.watch(getStudentCvUseCaseProvider)(studentId);
  return result.when(success: (cv) => cv, failure: (failure) => throw failure);
}, retry: _noRetry);

/// Başvuru listesinde o an okunan kayıt sayısı; "Daha fazla göster" ile artar (NFR-05).
final companyApplicationsLimitProvider = NotifierProvider.autoDispose
    .family<ApplicationsLimit, int, String?>((_) => ApplicationsLimit());

final allApplicationsLimitProvider = NotifierProvider.autoDispose<ApplicationsLimit, int>(ApplicationsLimit.new);

class ApplicationsLimit extends Notifier<int> {
  static const pageSize = 50;

  @override
  int build() => pageSize;

  void showMore() => state += pageSize;
}

/// Şirkete gelen başvurular, canlı. Parametre ilanın ID'sidir; null ise bütün ilanlar.
final companyApplicationsProvider =
    StreamProvider.autoDispose.family<List<Application>, String?>((ref, postingId) {
  final companyId = ref.watch(currentUserProvider.select((user) => user.value?.companyId));
  if (companyId == null) return Stream.value(const []);
  return ref.cached(ref.watch(watchCompanyApplicationsUseCaseProvider)(
    companyId,
    postingId: postingId,
    limit: ref.watch(companyApplicationsLimitProvider(postingId)),
  ));
}, retry: _noRetry);

/// Sistemdeki bütün başvurular, canlı (S29).
final allApplicationsProvider = StreamProvider.autoDispose<List<Application>>(
    (ref) => ref.watch(watchAllApplicationsUseCaseProvider)(limit: ref.watch(allApplicationsLimitProvider)),
    retry: _noRetry);

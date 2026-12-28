import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/provider_cache.dart';
import '../../domain/entities/interview.dart';
import '../../domain/repositories/interview_repository.dart';
import '../../domain/usecases/cancel_interview_use_case.dart';
import '../../domain/usecases/get_interview_use_case.dart';
import '../../domain/usecases/record_interview_result_use_case.dart';
import '../../domain/usecases/schedule_interview_use_case.dart';
import '../../domain/usecases/update_interview_use_case.dart';
import '../../domain/usecases/watch_application_interviews_use_case.dart';
import '../../domain/usecases/watch_my_interviews_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final cancelInterviewUseCaseProvider = Provider<CancelInterviewUseCase>((ref) => sl());
final getInterviewUseCaseProvider = Provider<GetInterviewUseCase>((ref) => sl());
final recordInterviewResultUseCaseProvider = Provider<RecordInterviewResultUseCase>((ref) => sl());
final scheduleInterviewUseCaseProvider = Provider<ScheduleInterviewUseCase>((ref) => sl());
final updateInterviewUseCaseProvider = Provider<UpdateInterviewUseCase>((ref) => sl());
final watchApplicationInterviewsUseCaseProvider = Provider<WatchApplicationInterviewsUseCase>((ref) => sl());
final watchMyInterviewsUseCaseProvider = Provider<WatchMyInterviewsUseCase>((ref) => sl());

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? _noRetry(int retryCount, Object error) => null;

/// Giriş yapan öğrencinin mülakatları, canlı (S14). Diğer rollerde boştur.
final myInterviewsProvider = StreamProvider.autoDispose<List<Interview>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session.role != AppRole.student) return Stream.value(const []);
  return ref.cached(ref.watch(watchMyInterviewsUseCaseProvider)(session.userId!));
}, retry: _noRetry);

/// Bir başvurunun mülakatları, canlı (S12, S19).
final applicationInterviewsProvider = StreamProvider.autoDispose.family<List<Interview>, InterviewFilter>(
    (ref, filter) => ref.watch(watchApplicationInterviewsUseCaseProvider)(filter),
    retry: _noRetry);

/// Düzenlenecek mülakat (S20). Form açıkken alanlar değişmesin diye canlı dinlenmez.
final interviewByIdProvider = FutureProvider.autoDispose.family<Interview, String>((ref, interviewId) async {
  final result = await ref.watch(getInterviewUseCaseProvider)(interviewId);
  return result.when(success: (interview) => interview, failure: (failure) => throw failure);
}, retry: _noRetry);

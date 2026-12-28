import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/provider_cache.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../../domain/entities/posting.dart';
import '../../domain/usecases/change_posting_status_use_case.dart';
import '../../domain/usecases/create_posting_use_case.dart';
import '../../domain/usecases/delete_posting_use_case.dart';
import '../../domain/usecases/get_company_published_postings_use_case.dart';
import '../../domain/usecases/get_posting_by_id_use_case.dart';
import '../../domain/usecases/get_published_postings_use_case.dart';
import '../../domain/usecases/remove_posting_by_career_center_use_case.dart';
import '../../domain/usecases/toggle_saved_posting_use_case.dart';
import '../../domain/usecases/update_posting_use_case.dart';
import '../../domain/usecases/watch_company_postings_use_case.dart';
import '../../domain/usecases/watch_saved_postings_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final changePostingStatusUseCaseProvider = Provider<ChangePostingStatusUseCase>((ref) => sl());
final createPostingUseCaseProvider = Provider<CreatePostingUseCase>((ref) => sl());
final deletePostingUseCaseProvider = Provider<DeletePostingUseCase>((ref) => sl());
final getCompanyPublishedPostingsUseCaseProvider = Provider<GetCompanyPublishedPostingsUseCase>((ref) => sl());
final getPostingByIdUseCaseProvider = Provider<GetPostingByIdUseCase>((ref) => sl());
final getPublishedPostingsUseCaseProvider = Provider<GetPublishedPostingsUseCase>((ref) => sl());
final removePostingByCareerCenterUseCaseProvider = Provider<RemovePostingByCareerCenterUseCase>((ref) => sl());
final toggleSavedPostingUseCaseProvider = Provider<ToggleSavedPostingUseCase>((ref) => sl());
final updatePostingUseCaseProvider = Provider<UpdatePostingUseCase>((ref) => sl());
final watchCompanyPostingsUseCaseProvider = Provider<WatchCompanyPostingsUseCase>((ref) => sl());
final watchSavedPostingsUseCaseProvider = Provider<WatchSavedPostingsUseCase>((ref) => sl());

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? noRetry(int retryCount, Object error) => null;

final postingByIdProvider = FutureProvider.autoDispose.family<Posting, String>((ref, postingId) async {
  final result = await ref.watch(getPostingByIdUseCaseProvider)(postingId);
  return result.when(success: (posting) => posting, failure: (failure) => throw failure);
}, retry: noRetry);

/// Herkese açık şirket sayfasındaki ilanlar.
final companyPublishedPostingsProvider =
    FutureProvider.autoDispose.family<List<Posting>, String>((ref, companyId) async {
  final result = await ref.watch(getCompanyPublishedPostingsUseCaseProvider)(companyId);
  return result.when(success: (postings) => postings, failure: (failure) => throw failure);
}, retry: noRetry);

/// Giriş yapan yetkilinin şirketine ait bütün ilanlar, canlı.
final myPostingsProvider = StreamProvider.autoDispose<List<Posting>>((ref) {
  final companyId = ref.watch(currentUserProvider.select((user) => user.value?.companyId));
  if (companyId == null) return Stream.value(const []);
  return ref.cached(ref.watch(watchCompanyPostingsUseCaseProvider)(companyId));
}, retry: noRetry);

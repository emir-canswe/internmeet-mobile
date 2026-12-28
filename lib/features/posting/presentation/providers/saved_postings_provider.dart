import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/provider_cache.dart';
import '../../domain/entities/saved_posting.dart';
import '../../domain/usecases/toggle_saved_posting_use_case.dart';
import 'posting_providers.dart';

/// Giriş yapan öğrencinin kaydettiği ilanlar, canlı. Diğer rollerde boştur.
final savedPostingsProvider = StreamProvider.autoDispose<List<SavedPosting>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session.role != AppRole.student) return Stream.value(const []);
  return ref.cached(ref.watch(watchSavedPostingsUseCaseProvider)(session.userId!));
}, retry: noRetry);

/// İlan kayıtlı mı? Liste henüz okunmadıysa null.
final isPostingSavedProvider = Provider.autoDispose.family<bool?, String>((ref, postingId) => ref.watch(
    savedPostingsProvider.select((saved) => saved.value?.any((posting) => posting.postingId == postingId))));

final savedPostingControllerProvider =
    NotifierProvider.autoDispose<SavedPostingController, Set<String>>(SavedPostingController.new);

/// Kaydet / kaldır. Durum, işlemi süren ilanların ID'leridir; üst üste dokunmayı engeller.
class SavedPostingController extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// Başarılıysa null döner.
  Future<Failure?> toggle(SavedPosting posting, {required bool isSaved}) async {
    state = {...state, posting.postingId};
    final result = await ref.read(toggleSavedPostingUseCaseProvider)(ToggleSavedPostingParams(
      userId: ref.read(sessionProvider).userId!,
      posting: posting,
      isSaved: isSaved,
    ));
    if (ref.mounted) state = {...state}..remove(posting.postingId);
    return result.when(success: (_) => null, failure: (failure) => failure);
  }
}

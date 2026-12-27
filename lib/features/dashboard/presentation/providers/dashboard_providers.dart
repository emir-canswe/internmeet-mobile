import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/use_case.dart';
import '../../../application/presentation/providers/application_providers.dart';
import '../../../posting/domain/entities/posting.dart';
import '../../domain/usecases/get_latest_open_postings_use_case.dart';

final getLatestOpenPostingsUseCaseProvider = Provider<GetLatestOpenPostingsUseCase>((ref) => sl());

final latestOpenPostingsProvider = FutureProvider.autoDispose<List<Posting>>((ref) async {
  final result = await ref.watch(getLatestOpenPostingsUseCaseProvider)(const NoParams());
  return result.when(success: (postings) => postings, failure: (failure) => throw failure);
}, retry: (_, _) => null); // hata olursa kullanıcı "Tekrar dene"ye basar

/// Öğrenciye önerilen ilanlar: başvurdukları çıkarılır. Başvurular okunamazsa hepsi gösterilir (DASH-R2).
final suggestedPostingsProvider = Provider.autoDispose<AsyncValue<List<Posting>>>((ref) {
  const maxShown = 3;
  final applied = {
    for (final application in ref.watch(myApplicationsProvider).value ?? const []) application.postingId,
  };
  return ref.watch(latestOpenPostingsProvider).whenData(
      (postings) => postings.where((posting) => !applied.contains(posting.id)).take(maxShown).toList());
});

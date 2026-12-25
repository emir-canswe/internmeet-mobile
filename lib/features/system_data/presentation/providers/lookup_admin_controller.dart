import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/lookup_item.dart';
import '../../domain/usecases/save_lookup_item_use_case.dart';
import '../../domain/usecases/set_lookup_item_active_use_case.dart';
import 'lookup_providers.dart';

final saveLookupItemUseCaseProvider = Provider<SaveLookupItemUseCase>((ref) => sl());
final setLookupItemActiveUseCaseProvider = Provider<SetLookupItemActiveUseCase>((ref) => sl());

final lookupAdminControllerProvider =
    AsyncNotifierProvider.autoDispose<LookupAdminController, void>(LookupAdminController.new);

/// Admin'in kaydetme ve pasifleştirme işlemleri; işlem sürerken loading.
class LookupAdminController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Başarılıysa null döner.
  Future<Failure?> save(LookupItem item) => _run(item, () => ref.read(saveLookupItemUseCaseProvider)(item));

  Future<Failure?> setActive(LookupItem item, {required bool isActive}) => _run(
        item,
        () => ref.read(setLookupItemActiveUseCaseProvider)(SetLookupItemActiveParams(item, isActive: isActive)),
      );

  Future<Failure?> _run(LookupItem item, Future<Result<void>> Function() action) async {
    // İşlem bitmeden ekran kapansa da önbellek yenilensin.
    final link = ref.keepAlive();
    state = const AsyncLoading();
    final failure = (await action()).when(success: (_) => null, failure: (f) => f);
    if (failure == null) _refresh(item);
    state = const AsyncData(null);
    link.close();
    return failure;
  }

  /// Önbellekteki liste yeniden okunur; değişiklik formlarda hemen görünür.
  void _refresh(LookupItem item) => ref.invalidate(switch (item) {
        Sector() => sectorsProvider,
        City() => citiesProvider,
        University() => universitiesProvider,
        Skill() => skillsProvider,
      });
}

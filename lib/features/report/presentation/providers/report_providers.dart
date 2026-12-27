import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/system_count.dart';
import '../../domain/usecases/get_new_application_count_use_case.dart';
import '../../domain/usecases/get_system_count_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final getSystemCountUseCaseProvider = Provider<GetSystemCountUseCase>((ref) => sl());
final getNewApplicationCountUseCaseProvider = Provider<GetNewApplicationCountUseCase>((ref) => sl());

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? _noRetry(int retryCount, Object error) => null;

final systemCountProvider = FutureProvider.autoDispose.family<int, SystemCount>((ref, count) async {
  final result = await ref.watch(getSystemCountUseCaseProvider)(count);
  return result.when(success: (value) => value, failure: (failure) => throw failure);
}, retry: _noRetry);

final newApplicationCountProvider = FutureProvider.autoDispose.family<int, String>((ref, companyId) async {
  final result = await ref.watch(getNewApplicationCountUseCaseProvider)(companyId);
  return result.when(success: (value) => value, failure: (failure) => throw failure);
}, retry: _noRetry);

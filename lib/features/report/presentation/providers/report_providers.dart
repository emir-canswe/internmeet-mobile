import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../domain/entities/acceptance_rate.dart';
import '../../domain/entities/chart_item.dart';
import '../../domain/entities/system_count.dart';
import '../../domain/usecases/get_acceptance_rate_use_case.dart';
import '../../domain/usecases/get_company_status_distribution_use_case.dart';
import '../../domain/usecases/get_most_applied_postings_use_case.dart';
import '../../domain/usecases/get_new_application_count_use_case.dart';
import '../../domain/usecases/get_sector_distribution_use_case.dart';
import '../../domain/usecases/get_system_count_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final getSystemCountUseCaseProvider = Provider<GetSystemCountUseCase>((ref) => sl());
final getNewApplicationCountUseCaseProvider = Provider<GetNewApplicationCountUseCase>((ref) => sl());
final getAcceptanceRateUseCaseProvider = Provider<GetAcceptanceRateUseCase>((ref) => sl());
final getSectorDistributionUseCaseProvider = Provider<GetSectorDistributionUseCase>((ref) => sl());
final getMostAppliedPostingsUseCaseProvider = Provider<GetMostAppliedPostingsUseCase>((ref) => sl());
final getCompanyStatusDistributionUseCaseProvider =
    Provider<GetCompanyStatusDistributionUseCase>((ref) => sl());

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? _noRetry(int retryCount, Object error) => null;

Future<T> _load<T>(Future<Result<T>> request) async =>
    (await request).when(success: (value) => value, failure: (failure) => throw failure);

final systemCountProvider = FutureProvider.autoDispose.family<int, SystemCount>(
    (ref, count) => _load(ref.watch(getSystemCountUseCaseProvider)(count)),
    retry: _noRetry);

final newApplicationCountProvider = FutureProvider.autoDispose.family<int, String>(
    (ref, companyId) => _load(ref.watch(getNewApplicationCountUseCaseProvider)(companyId)),
    retry: _noRetry);

final acceptanceRateProvider = FutureProvider.autoDispose<AcceptanceRate>(
    (ref) => _load(ref.watch(getAcceptanceRateUseCaseProvider)(const NoParams())),
    retry: _noRetry);

final sectorDistributionProvider = FutureProvider.autoDispose<List<ChartItem>>(
    (ref) => _load(ref.watch(getSectorDistributionUseCaseProvider)(const NoParams())),
    retry: _noRetry);

final mostAppliedPostingsProvider = FutureProvider.autoDispose<List<ChartItem>>(
    (ref) => _load(ref.watch(getMostAppliedPostingsUseCaseProvider)(const NoParams())),
    retry: _noRetry);

final companyStatusDistributionProvider = FutureProvider.autoDispose.family<Map<ApplicationStatus, int>, String>(
    (ref, companyId) => _load(ref.watch(getCompanyStatusDistributionUseCaseProvider)(companyId)),
    retry: _noRetry);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/use_case.dart';
import '../../domain/entities/lookup_item.dart';
import '../../domain/usecases/get_cities_use_case.dart';
import '../../domain/usecases/get_sectors_use_case.dart';
import '../../domain/usecases/get_skills_use_case.dart';
import '../../domain/usecases/get_universities_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final getSectorsUseCaseProvider = Provider<GetSectorsUseCase>((ref) => sl());
final getCitiesUseCaseProvider = Provider<GetCitiesUseCase>((ref) => sl());
final getUniversitiesUseCaseProvider = Provider<GetUniversitiesUseCase>((ref) => sl());
final getSkillsUseCaseProvider = Provider<GetSkillsUseCase>((ref) => sl());

/// Listeler ilk ihtiyaçta bir kez okunur, uygulama kapanana kadar bellekte kalır (SYS-R1): provider'lar
/// autoDispose değildir. Pasif kayıtlar da içindedir; formlar [ActiveLookupItems.active] ile süzer (SYS-R2).
final sectorsProvider =
    FutureProvider<List<Sector>>((ref) => _load(ref.watch(getSectorsUseCaseProvider)), retry: _noRetry);
final citiesProvider =
    FutureProvider<List<City>>((ref) => _load(ref.watch(getCitiesUseCaseProvider)), retry: _noRetry);
final universitiesProvider =
    FutureProvider<List<University>>((ref) => _load(ref.watch(getUniversitiesUseCaseProvider)), retry: _noRetry);
final skillsProvider =
    FutureProvider<List<Skill>>((ref) => _load(ref.watch(getSkillsUseCaseProvider)), retry: _noRetry);

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? _noRetry(int retryCount, Object error) => null;

Future<List<T>> _load<T>(UseCase<List<T>, NoParams> useCase) async {
  final result = await useCase(const NoParams());
  return result.when(success: (items) => items, failure: (failure) => throw failure);
}

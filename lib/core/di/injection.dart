import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/change_password_use_case.dart';
import '../../features/auth/domain/usecases/delete_account_use_case.dart';
import '../../features/auth/domain/usecases/send_password_reset_use_case.dart';
import '../../features/auth/domain/usecases/sign_in_use_case.dart';
import '../../features/auth/domain/usecases/sign_out_use_case.dart';
import '../../features/auth/domain/usecases/sign_up_use_case.dart';
import '../../features/auth/domain/usecases/watch_current_user_use_case.dart';
import '../../features/system_data/data/datasources/lookup_remote_data_source.dart';
import '../../features/system_data/data/repositories/lookup_repository_impl.dart';
import '../../features/system_data/domain/repositories/lookup_repository.dart';
import '../../features/system_data/domain/usecases/get_cities_use_case.dart';
import '../../features/system_data/domain/usecases/get_sectors_use_case.dart';
import '../../features/system_data/domain/usecases/get_skills_use_case.dart';
import '../../features/system_data/domain/usecases/get_universities_use_case.dart';
import '../../features/system_data/domain/usecases/save_lookup_item_use_case.dart';
import '../../features/system_data/domain/usecases/set_lookup_item_active_use_case.dart';

/// Uygulamadaki nesnelerin kayıt yeri. Gerçek sınıflar burada kaydedilir; onları kullanan kod yalnızca
/// soyut sınıfı bilir (Dependency Inversion).
final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // Dış servisler (Firebase)
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // Her modül kendi data source, repository ve use case'lerini aşağıda kaydeder.
  _registerAuth();
  _registerSystemData();
}

void _registerAuth() {
  sl
    ..registerLazySingleton(() => AuthRemoteDataSource(sl(), sl()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton(() => SignInUseCase(sl()))
    ..registerLazySingleton(() => SignUpUseCase(sl()))
    ..registerLazySingleton(() => SignOutUseCase(sl()))
    ..registerLazySingleton(() => SendPasswordResetUseCase(sl()))
    ..registerLazySingleton(() => ChangePasswordUseCase(sl()))
    ..registerLazySingleton(() => DeleteAccountUseCase(sl()))
    ..registerLazySingleton(() => WatchCurrentUserUseCase(sl()));
}

void _registerSystemData() {
  sl
    ..registerLazySingleton(() => LookupRemoteDataSource(sl()))
    ..registerLazySingleton<LookupRepository>(() => LookupRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetCitiesUseCase(sl()))
    ..registerLazySingleton(() => GetSectorsUseCase(sl()))
    ..registerLazySingleton(() => GetSkillsUseCase(sl()))
    ..registerLazySingleton(() => GetUniversitiesUseCase(sl()))
    ..registerLazySingleton(() => SaveLookupItemUseCase(sl()))
    ..registerLazySingleton(() => SetLookupItemActiveUseCase(sl()));
}

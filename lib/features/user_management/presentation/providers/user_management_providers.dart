import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../domain/usecases/change_user_role_use_case.dart';
import '../../domain/usecases/get_user_by_id_use_case.dart';
import '../../domain/usecases/search_users_use_case.dart';
import '../../domain/usecases/set_user_active_use_case.dart';
import '../../domain/usecases/watch_audit_logs_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final searchUsersUseCaseProvider = Provider<SearchUsersUseCase>((ref) => sl());
final getUserByIdUseCaseProvider = Provider<GetUserByIdUseCase>((ref) => sl());
final changeUserRoleUseCaseProvider = Provider<ChangeUserRoleUseCase>((ref) => sl());
final setUserActiveUseCaseProvider = Provider<SetUserActiveUseCase>((ref) => sl());
final watchAuditLogsUseCaseProvider = Provider<WatchAuditLogsUseCase>((ref) => sl());

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? noRetry(int retryCount, Object error) => null;

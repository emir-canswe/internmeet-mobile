import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../domain/usecases/change_password_use_case.dart';
import '../../domain/usecases/delete_account_use_case.dart';
import '../../domain/usecases/send_password_reset_use_case.dart';
import '../../domain/usecases/sign_in_use_case.dart';
import '../../domain/usecases/sign_out_use_case.dart';
import '../../domain/usecases/sign_up_use_case.dart';
import '../../domain/usecases/watch_current_user_use_case.dart';

/// get_it'teki use case'leri Riverpod'a açar. Testlerde sahteleriyle değiştirilir (override).
final signInUseCaseProvider = Provider<SignInUseCase>((ref) => sl());
final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) => sl());
final signOutUseCaseProvider = Provider<SignOutUseCase>((ref) => sl());
final sendPasswordResetUseCaseProvider = Provider<SendPasswordResetUseCase>((ref) => sl());
final changePasswordUseCaseProvider = Provider<ChangePasswordUseCase>((ref) => sl());
final deleteAccountUseCaseProvider = Provider<DeleteAccountUseCase>((ref) => sl());
final watchCurrentUserUseCaseProvider = Provider<WatchCurrentUserUseCase>((ref) => sl());

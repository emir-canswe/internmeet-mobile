import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/provider_cache.dart';
import '../../domain/entities/student_cv.dart';
import '../../domain/usecases/delete_cv_item_use_case.dart';
import '../../domain/usecases/get_student_cv_use_case.dart';
import '../../domain/usecases/save_cv_item_use_case.dart';
import '../../domain/usecases/save_personal_info_use_case.dart';
import '../../domain/usecases/watch_my_cv_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final watchMyCvUseCaseProvider = Provider<WatchMyCvUseCase>((ref) => sl());
final getStudentCvUseCaseProvider = Provider<GetStudentCvUseCase>((ref) => sl());
final savePersonalInfoUseCaseProvider = Provider<SavePersonalInfoUseCase>((ref) => sl());
final saveCvItemUseCaseProvider = Provider<SaveCvItemUseCase>((ref) => sl());
final deleteCvItemUseCaseProvider = Provider<DeleteCvItemUseCase>((ref) => sl());

/// Giriş yapan öğrencinin CV'si, canlı.
final myCvProvider = StreamProvider.autoDispose<StudentCv>((ref) {
  final studentId = ref.watch(sessionProvider.select((session) => session.userId));
  if (studentId == null) return const Stream.empty();
  return ref.cached(ref.watch(watchMyCvUseCaseProvider)(studentId));
}, retry: (_, _) => null); // hata olursa kullanıcı "Tekrar dene"ye basar

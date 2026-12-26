import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/company_info.dart';
import '../../domain/usecases/create_company_use_case.dart';
import '../../domain/usecases/update_company_use_case.dart';
import 'company_providers.dart';

final companyFormControllerProvider =
    AsyncNotifierProvider.autoDispose<CompanyFormController, void>(CompanyFormController.new);

/// Şirket formunun kaydetme işlemleri; işlem sürerken loading. Metotlar başarılıysa null döner.
class CompanyFormController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> create(CompanyInfo info, {required String memberTitle}) =>
      _run(() => ref.read(createCompanyUseCaseProvider)(CreateCompanyParams(
            ownerId: ref.read(sessionProvider).userId!,
            currentCompanyId: ref.read(currentUserProvider).value?.companyId,
            memberTitle: memberTitle,
            info: info,
          )));

  Future<Failure?> saveChanges(Company company, CompanyInfo info) =>
      _run(() => ref.read(updateCompanyUseCaseProvider)(UpdateCompanyParams(company: company, info: info)));

  Future<Failure?> _run(Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (ref.mounted) state = const AsyncData(null);
    return result.when(success: (_) => null, failure: (failure) => failure);
  }
}

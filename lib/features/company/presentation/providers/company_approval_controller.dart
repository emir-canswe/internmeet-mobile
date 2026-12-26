import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/company.dart';
import '../../domain/usecases/approve_company_use_case.dart';
import '../../domain/usecases/reject_company_use_case.dart';
import 'company_providers.dart';

final companyApprovalControllerProvider =
    AsyncNotifierProvider.autoDispose<CompanyApprovalController, void>(CompanyApprovalController.new);

/// Onay ve red işlemleri; işlem sürerken loading. Metotlar başarılıysa null döner.
class CompanyApprovalController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> approve(Company company) {
    final session = ref.read(sessionProvider);
    return _run(() => ref.read(approveCompanyUseCaseProvider)(ApproveCompanyParams(
          company: company,
          reviewerId: session.userId!,
          reviewerRole: session.role,
        )));
  }

  Future<Failure?> reject(Company company, String reason) {
    final session = ref.read(sessionProvider);
    return _run(() => ref.read(rejectCompanyUseCaseProvider)(RejectCompanyParams(
          company: company,
          reviewerId: session.userId!,
          reviewerRole: session.role,
          reason: reason,
        )));
  }

  Future<Failure?> _run(Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (ref.mounted) state = const AsyncData(null);
    return result.when(success: (_) => null, failure: (failure) => failure);
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_draft.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/application/domain/services/application_status_policy.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/apply_to_posting_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/change_application_status_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/withdraw_application_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_status.dart';

import '../../posting/fake_posting_repository.dart';
import '../../student_cv/fake_cv_repository.dart';
import '../fake_application_repository.dart';

void main() {
  late FakeApplicationRepository repository;
  setUp(() => repository = FakeApplicationRepository());

  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (f) => f);

  test('durum geçişleri 06 §3.1 tablosuyla aynı (T-APP-01, DB-05)', () {
    const s = ApplicationStatus.values;
    const allowed = {
      (ApplicationStatus.pending, ApplicationStatus.reviewing),
      (ApplicationStatus.pending, ApplicationStatus.rejected),
      (ApplicationStatus.reviewing, ApplicationStatus.interview),
      (ApplicationStatus.reviewing, ApplicationStatus.accepted),
      (ApplicationStatus.reviewing, ApplicationStatus.rejected),
      (ApplicationStatus.interview, ApplicationStatus.accepted),
      (ApplicationStatus.interview, ApplicationStatus.rejected),
    };
    for (final from in s) {
      for (final to in s) {
        expect(ApplicationStatusPolicy.canCompanyChange(from, to), allowed.contains((from, to)),
            reason: '$from → $to');
      }
    }
    expect(s.where(ApplicationStatusPolicy.isFinal),
        [ApplicationStatus.accepted, ApplicationStatus.rejected, ApplicationStatus.withdrawn]);
  });

  test('başvuru ID\'si ilan ve öğrenciden üretilir (APP-R3)', () {
    expect(Application.idOf('p1', 'u1'), 'p1_u1');
  });

  group('Başvurma', () {
    Future<Failure?> apply({Posting? posting, bool isCvComplete = true, String? coverLetter}) async =>
        failureOf(await ApplyToPostingUseCase(repository)(ApplicationDraft(
          posting: posting ?? samplePosting(),
          profile: isCvComplete ? completeProfile : sampleProfile,
          universityName: 'ODTÜ',
          coverLetter: coverLetter,
        )));

    test('CV eksikse başvurulamaz (T-APP-02, FR-CV-08)', () async {
      expect((await apply(isCvComplete: false))?.message, 'Başvurmak için CV\'nizi tamamlayın.');
      expect(repository.applications, isEmpty);
    });

    test('aynı ilana ikinci kez başvurulamaz (T-APP-03, FR-APP-02)', () async {
      expect(await apply(), isNull);
      expect((await apply())?.message, 'Bu ilana zaten başvurdunuz.');
      expect(repository.applications, hasLength(1));
    });

    test('kapalı ya da dolu ilana başvurulamaz', () async {
      for (final posting in [samplePosting(status: PostingStatus.closed), samplePosting(acceptedCount: 3)]) {
        expect((await apply(posting: posting))?.message, 'Bu ilan başvuruya kapalı.');
      }
    });

    test('ön yazı en fazla 1000 karakter', () async {
      expect(await apply(coverLetter: 'a' * 1001), isA<ValidationFailure>());
      expect(await apply(coverLetter: 'a' * 1000), isNull);
    });
  });

  test('sonuçlanmış başvuru geri çekilemez (T-APP-06, FR-APP-04)', () async {
    for (final status in ApplicationStatus.values) {
      final application = sampleApplication(status);
      repository.applications
        ..clear()
        ..add(application);
      final failure = failureOf(await WithdrawApplicationUseCase(repository)(application));
      expect(failure, ApplicationStatusPolicy.isFinal(status) ? isA<ValidationFailure>() : isNull,
          reason: '$status');
    }
  });

  test('şirket: geçersiz geçiş ve gerekçesiz red kabul edilmez', () async {
    final application = sampleApplication(ApplicationStatus.pending);
    repository.applications.add(application);
    Future<Failure?> change(ApplicationStatus to, {String? note}) async =>
        failureOf(await ChangeApplicationStatusUseCase(repository)(ChangeApplicationStatusParams(
            application: application, to: to, changedBy: 'owner1', note: note)));

    expect(await change(ApplicationStatus.accepted), isA<ValidationFailure>());
    expect((await change(ApplicationStatus.rejected, note: '  '))?.message, 'Reddetme gerekçesi girin.');
    expect(repository.applications.single, application);
    expect(await change(ApplicationStatus.rejected, note: 'Kontenjan için uygun değil.'), isNull);
    expect(repository.applications.single.status, ApplicationStatus.rejected);
  });
}

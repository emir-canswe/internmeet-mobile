import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/core/utils/use_case.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/report/domain/entities/acceptance_rate.dart';
import 'package:internmeet_mobile/features/report/domain/entities/chart_item.dart';
import 'package:internmeet_mobile/features/report/domain/services/chart_items.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_acceptance_rate_use_case.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_company_status_distribution_use_case.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_sector_distribution_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/entities/lookup_item.dart';

import '../posting/fake_posting_repository.dart';
import '../system_data/fake_lookup_repository.dart';
import 'fake_report_repository.dart';

void main() {
  late FakeReportRepository reports;
  setUp(() => reports = FakeReportRepository());

  T valueOf<T>(Result<T> result) => result.when(success: (value) => value, failure: (failure) => throw failure);

  test('kabul oranı: 3 kabul 1 red %75, hiç sonuç yoksa "–" (T-REP-01, REP-R1)', () async {
    expect(const AcceptanceRate(accepted: 3, rejected: 1).label, '%75');
    expect(const AcceptanceRate(accepted: 0, rejected: 2).label, '%0');
    expect(const AcceptanceRate(accepted: 0, rejected: 0).label, '–');

    reports.statusCounts.addAll({ApplicationStatus.accepted: 3, ApplicationStatus.rejected: 1});
    final rate = valueOf(await GetAcceptanceRateUseCase(reports)(const NoParams()));
    expect(rate, const AcceptanceRate(accepted: 3, rejected: 1));
    expect(reports.requestedCompanies, [null]);
  });

  test('şirket dağılımı yalnızca kendi companyId\'siyle sorgulanır (REP-R4)', () async {
    final counts = valueOf(await GetCompanyStatusDistributionUseCase(reports)('c1'));
    expect(reports.requestedCompanies, ['c1']);
    expect(counts.keys, ApplicationStatus.values);
  });

  group('sektör dağılımı (REP-R2)', () {
    Future<Result<List<ChartItem>>> load(List<LookupItem> items) =>
        GetSectorDistributionUseCase(reports, FakeLookupRepository(items))(const NoParams());

    test('pasif ve boş sektör çıkmaz, büyükten küçüğe dizilir', () async {
      reports.sectorCounts.addAll({'a': 2, 'b': 5, 'pasif': 9});
      final items = valueOf(await load(const [
        Sector(id: 'a', name: 'A'),
        Sector(id: 'b', name: 'B'),
        Sector(id: 'bos', name: 'Boş'),
        Sector(id: 'pasif', name: 'Pasif', isActive: false),
      ]));
      expect(items, const [ChartItem('B', 5), ChartItem('A', 2)]);
    });

    test('sayılar okunamazsa hata döner', () async {
      reports.sectorFailure = const NetworkFailure();
      expect((await load(const [Sector(id: 'a', name: 'A')])), isA<Error<List<ChartItem>>>());
    });
  });

  test('beşten fazla dilim "Diğer"de toplanır, toplam değişmez', () {
    final items = ChartItems.largest([for (var i = 1; i <= 7; i++) ChartItem('$i', i)]);
    expect(items.map((item) => item.value), [7, 6, 5, 4, 3, 3]);
    expect(items.last.label, ChartItems.otherLabel);
  });

  test('en çok başvuru alan ilanlar: sıfırlar çizilmez, en fazla 5 ilan (REP-R3)', () {
    final items = ChartItems.mostApplied(
      [for (var i = 0; i <= 6; i++) samplePosting(id: '$i', title: 'İlan $i', applicationCount: i)],
      withCompany: true,
    );
    expect(items.map((item) => item.value), [6, 5, 4, 3, 2]);
    expect(items.first.label, 'İlan 6 · Test Yazılım A.Ş.');
  });
}

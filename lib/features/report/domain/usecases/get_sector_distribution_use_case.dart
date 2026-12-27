import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../system_data/domain/entities/lookup_item.dart';
import '../../../system_data/domain/repositories/lookup_repository.dart';
import '../entities/chart_item.dart';
import '../repositories/report_repository.dart';
import '../services/chart_items.dart';

/// Yayındaki ilanların aktif sektörlere dağılımı (FR-REP-02, REP-R2).
class GetSectorDistributionUseCase implements UseCase<List<ChartItem>, NoParams> {
  const GetSectorDistributionUseCase(this._reports, this._lookups);
  final ReportRepository _reports;
  final LookupRepository _lookups;

  @override
  Future<Result<List<ChartItem>>> call(NoParams params) async {
    final sectors = await _lookups.getSectors();
    return sectors.when<Future<Result<List<ChartItem>>>>(
      success: (all) => _countOf(all.active),
      failure: (failure) async => Error(failure),
    );
  }

  Future<Result<List<ChartItem>>> _countOf(List<Sector> sectors) async {
    final result = await _reports.getPublishedCountsBySector(sectors.map((sector) => sector.id));
    return result.when<Result<List<ChartItem>>>(
      success: (counts) => Success(ChartItems.largest([
        for (final sector in sectors) ChartItem(sector.name, counts[sector.id] ?? 0),
      ])),
      failure: Error.new,
    );
  }
}

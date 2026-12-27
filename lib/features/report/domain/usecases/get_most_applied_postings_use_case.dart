import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/chart_item.dart';
import '../repositories/report_repository.dart';
import '../services/chart_items.dart';

/// Sistemde en çok başvuru alan 5 ilan (FR-REP-02, REP-R3).
class GetMostAppliedPostingsUseCase implements UseCase<List<ChartItem>, NoParams> {
  const GetMostAppliedPostingsUseCase(this._repository);
  final ReportRepository _repository;

  static const _limit = 5;

  @override
  Future<Result<List<ChartItem>>> call(NoParams params) async {
    final result = await _repository.getMostAppliedPostings(limit: _limit);
    return result.when<Result<List<ChartItem>>>(
      success: (postings) => Success(ChartItems.mostApplied(postings, max: _limit, withCompany: true)),
      failure: Error.new,
    );
  }
}

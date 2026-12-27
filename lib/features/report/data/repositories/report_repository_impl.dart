import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/system_count.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_remote_data_source.dart';

class ReportRepositoryImpl implements ReportRepository {
  const ReportRepositoryImpl(this._remote);

  final ReportRemoteDataSource _remote;

  @override
  Future<Result<int>> getSystemCount(SystemCount count) => _guard(() => _remote.fetchSystemCount(count));

  @override
  Future<Result<int>> getNewApplicationCount(String companyId) =>
      _guard(() => _remote.fetchNewApplicationCount(companyId));

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}

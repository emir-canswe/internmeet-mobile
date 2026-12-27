import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../../posting/data/models/posting_model.dart';
import '../../../posting/domain/entities/posting.dart';
import '../../domain/entities/system_count.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_remote_data_source.dart';

class ReportRepositoryImpl implements ReportRepository {
  const ReportRepositoryImpl(this._remote);

  final ReportRemoteDataSource _remote;

  @override
  Future<Result<int>> getSystemCount(SystemCount count) => _guard(() => _remote.fetchSystemCount(count));

  @override
  Future<Result<Map<ApplicationStatus, int>>> getApplicationCounts(
    Set<ApplicationStatus> statuses, {
    String? companyId,
  }) =>
      _guard(() => _countEach(
          statuses, (status) => _remote.fetchApplicationCount(status, companyId: companyId)));

  @override
  Future<Result<Map<String, int>>> getPublishedCountsBySector(Iterable<String> sectorIds) =>
      _guard(() => _countEach(sectorIds, _remote.fetchPublishedCountOfSector));

  @override
  Future<Result<List<Posting>>> getMostAppliedPostings({required int limit}) => _guard(() async => [
        for (final doc in await _remote.fetchMostAppliedPostings(limit)) postingFromFirestore(doc.id, doc.data),
      ]);

  /// Her anahtarın sayısını aynı anda ister; sırayla beklemekten hızlıdır.
  static Future<Map<K, int>> _countEach<K>(Iterable<K> keys, Future<int> Function(K key) count) async =>
      Map.fromEntries(await Future.wait(keys.map((key) async => MapEntry(key, await count(key)))));

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/firestore_collections.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../../company/domain/entities/company_status.dart';
import '../../../posting/data/datasources/posting_remote_data_source.dart' show PostingDocument;
import '../../../posting/domain/entities/posting_status.dart';
import '../../domain/entities/system_count.dart';

/// Sayılar `count()` ile sunucuda hesaplanır; dokümanlar indirilmez (reporting.md §3).
class ReportRemoteDataSource {
  const ReportRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  Future<int> fetchSystemCount(SystemCount count) => _count(switch (count) {
        SystemCount.users => _firestore.collection(FirestoreCollections.users),
        SystemCount.students =>
          _firestore.collection(FirestoreCollections.users).where('role', isEqualTo: AppRole.student.code),
        SystemCount.companies => _firestore.collection(FirestoreCollections.companies),
        SystemCount.pendingCompanies => _firestore
            .collection(FirestoreCollections.companies)
            .where('status', isEqualTo: CompanyStatus.pending.code),
        SystemCount.publishedPostings => _firestore
            .collection(FirestoreCollections.internshipPostings)
            .where('status', isEqualTo: PostingStatus.published.code),
        SystemCount.applications => _firestore.collection(FirestoreCollections.applications),
      });

  /// [companyId] null ise sistem geneli sayılır; bunu güvenlik kuralları yalnızca personele açar.
  Future<int> fetchApplicationCount(ApplicationStatus status, {String? companyId}) {
    Query<Map<String, dynamic>> query = _firestore.collection(FirestoreCollections.applications);
    if (companyId != null) query = query.where('companyId', isEqualTo: companyId);
    return _count(query.where('status', isEqualTo: status.code));
  }

  Future<int> fetchPublishedCountOfSector(String sectorId) => _count(_firestore
      .collection(FirestoreCollections.internshipPostings)
      .where('status', isEqualTo: PostingStatus.published.code)
      .where('sectorId', isEqualTo: sectorId));

  Future<List<PostingDocument>> fetchMostAppliedPostings(int limit) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.internshipPostings)
        .orderBy('applicationCount', descending: true)
        .limit(limit)
        .get(const GetOptions(source: Source.server));
    return [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())];
  }

  static Future<int> _count(Query<Map<String, dynamic>> query) async => (await query.count().get()).count ?? 0;
}

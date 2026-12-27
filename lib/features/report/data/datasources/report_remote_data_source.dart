import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/firestore_collections.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../../company/domain/entities/company_status.dart';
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

  Future<int> fetchNewApplicationCount(String companyId) => _count(_firestore
      .collection(FirestoreCollections.applications)
      .where('companyId', isEqualTo: companyId)
      .where('status', isEqualTo: ApplicationStatus.pending.code));

  static Future<int> _count(Query<Map<String, dynamic>> query) async => (await query.count().get()).count ?? 0;
}

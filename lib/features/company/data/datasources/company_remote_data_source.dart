import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';

typedef CompanyDocument = ({String id, Map<String, dynamic> data});

/// Şirketlerle ilgili Firestore okumaları. Yazmalar repository'de BatchWriter ile yapılır.
class CompanyRemoteDataSource {
  const CompanyRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _companies =>
      _firestore.collection(FirestoreCollections.companies);

  Stream<CompanyDocument> watchById(String companyId) => _companies.doc(companyId).snapshots().map(_document);

  /// Telefondaki eski kopya değil, sunucudaki güncel hali okunur; bağlantı yoksa hata verir.
  Future<CompanyDocument> fetchById(String companyId) async =>
      _document(await _companies.doc(companyId).get(const GetOptions(source: Source.server)));

  Stream<List<CompanyDocument>> watchByStatus(String status, {required int limit}) => _companies
      .where('status', isEqualTo: status)
      .orderBy('createdAt')
      .limit(limit)
      .snapshots()
      .map(_documents);

  /// Şirketin bütün ilanları; ad, sektör ve şehir kopyalarını güncellemek için (COMP-R7).
  Future<List<CompanyDocument>> fetchPostings(String companyId) async => _documents(await _firestore
      .collection(FirestoreCollections.internshipPostings)
      .where('companyId', isEqualTo: companyId)
      .get(const GetOptions(source: Source.server)));

  static CompanyDocument _document(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: snapshot.metadata.isFromCache ? 'unavailable' : 'not-found',
      );
    }
    return (id: snapshot.id, data: data);
  }

  static List<CompanyDocument> _documents(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())];
}

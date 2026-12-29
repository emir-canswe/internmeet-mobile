import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';

typedef ApplicationDocument = ({String id, Map<String, dynamic> data});

/// Başvurularla ilgili Firestore okumaları. Yazmalar repository'de transaction ile yapılır.
class ApplicationRemoteDataSource {
  const ApplicationRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static const _fromServer = GetOptions(source: Source.server);

  CollectionReference<Map<String, dynamic>> get _applications =>
      _firestore.collection(FirestoreCollections.applications);

  /// `applications/{id}/status_history` yolu.
  static String historyPathOf(String applicationId) =>
      '${FirestoreCollections.applications}/$applicationId/${FirestoreCollections.statusHistory}';

  Stream<List<ApplicationDocument>> watchOfStudent(String studentId) => _applications
      .where('studentId', isEqualTo: studentId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(_documents);

  /// `companyId` koşulu her zaman vardır; güvenlik kuralı onsuz sorguya izin vermez.
  Stream<List<ApplicationDocument>> watchOfCompany(String companyId, {String? postingId, required int limit}) {
    var query = _applications.where('companyId', isEqualTo: companyId);
    if (postingId != null) query = query.where('postingId', isEqualTo: postingId);
    return query.orderBy('createdAt', descending: true).limit(limit).snapshots().map(_documents);
  }

  /// Koşulsuz sorgu; güvenlik kuralı yalnızca kariyer merkezi ve admin'e izin verir.
  Stream<List<ApplicationDocument>> watchAll({required int limit}) =>
      _applications.orderBy('createdAt', descending: true).limit(limit).snapshots().map(_documents);

  Stream<ApplicationDocument> watchById(String applicationId) =>
      _applications.doc(applicationId).snapshots().map((snapshot) {
        final data = snapshot.data();
        if (data == null) {
          throw FirebaseException(
            plugin: 'cloud_firestore',
            code: snapshot.metadata.isFromCache ? 'unavailable' : 'not-found',
          );
        }
        return (id: snapshot.id, data: data);
      });

  /// Eskiden yeniye.
  Stream<List<ApplicationDocument>> watchHistory(String applicationId) => _firestore
      .collection(historyPathOf(applicationId))
      .orderBy('changedAt')
      .snapshots()
      .map(_documents);

  /// Olmayan dokümanı okumaya güvenlik kuralı izin vermediği için ID ile değil sorguyla bakılır.
  Future<bool> exists({required String studentId, required String postingId}) async {
    final snapshot = await _applications
        .where('studentId', isEqualTo: studentId)
        .where('postingId', isEqualTo: postingId)
        .limit(1)
        .get(_fromServer);
    return snapshot.docs.isNotEmpty;
  }

  /// Başvurunun planlanmış mülakatlarının ID'leri.
  Future<List<String>> fetchScheduledInterviewIds({
    required String applicationId,
    required String studentId,
  }) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.interviews)
        .where('studentId', isEqualTo: studentId)
        .where('applicationId', isEqualTo: applicationId)
        .where('status', isEqualTo: 'scheduled')
        .get(_fromServer);
    return [for (final doc in snapshot.docs) doc.id];
  }

  static List<ApplicationDocument> _documents(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())];
}

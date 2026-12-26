import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../domain/entities/posting_status.dart';

typedef PostingDocument = ({String id, Map<String, dynamic> data});

/// Bir okumanın sonucu; [cursor] sonraki okumanın başlayacağı yer, başka kayıt yoksa null.
typedef PostingDocuments = ({List<PostingDocument> documents, Object? cursor});

/// İlanlarla ilgili Firestore okumaları. Yazmalar repository'de BatchWriter ile yapılır.
class PostingRemoteDataSource {
  const PostingRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  /// Telefondaki eski kopya değil sunucu okunur; bağlantı yoksa boş liste yerine hata gelir.
  static const _fromServer = GetOptions(source: Source.server);

  CollectionReference<Map<String, dynamic>> get _postings =>
      _firestore.collection(FirestoreCollections.internshipPostings);

  Query<Map<String, dynamic>> get _published =>
      _postings.where('status', isEqualTo: PostingStatus.published.code);

  /// Yayındaki ilanlar, en yeni üstte. Yalnızca `firestore.indexes.json`'da indeksi olan alanlarla
  /// sorgulanır; staj türü ve son tarih kontrolü repository'dedir.
  Future<PostingDocuments> fetchPublished({
    String? keyword,
    String? cityId,
    String? sectorId,
    String? workMode,
    Object? cursor,
    required int limit,
  }) async {
    var query = _published;
    if (keyword != null) query = query.where('searchKeywords', arrayContains: keyword);
    if (cityId != null) query = query.where('cityId', isEqualTo: cityId);
    if (sectorId != null) query = query.where('sectorId', isEqualTo: sectorId);
    if (workMode != null) query = query.where('workMode', isEqualTo: workMode);
    query = query.orderBy('publishedAt', descending: true).limit(limit);
    if (cursor != null) query = query.startAfterDocument(cursor as DocumentSnapshot<Map<String, dynamic>>);

    final snapshot = await query.get(_fromServer);
    return (
      documents: _documents(snapshot),
      cursor: snapshot.docs.length < limit ? null : snapshot.docs.last,
    );
  }

  Future<PostingDocument> fetchById(String postingId) async {
    final snapshot = await _postings.doc(postingId).get(_fromServer);
    final data = snapshot.data();
    if (data == null) throw FirebaseException(plugin: 'cloud_firestore', code: 'not-found');
    return (id: snapshot.id, data: data);
  }

  Future<List<PostingDocument>> fetchPublishedOfCompany(String companyId) async =>
      _documents(await _published.where('companyId', isEqualTo: companyId).get(_fromServer));

  Stream<List<PostingDocument>> watchOfCompany(String companyId) => _postings
      .where('companyId', isEqualTo: companyId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(_documents);

  static List<PostingDocument> _documents(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())];
}

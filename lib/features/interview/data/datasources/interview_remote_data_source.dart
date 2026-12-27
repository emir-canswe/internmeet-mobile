import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../domain/repositories/interview_repository.dart';

typedef InterviewDocument = ({String id, Map<String, dynamic> data});

/// Mülakatlarla ilgili Firestore okumaları. Yazmalar repository'de transaction ile yapılır.
class InterviewRemoteDataSource {
  const InterviewRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  static const _fromServer = GetOptions(source: Source.server);

  CollectionReference<Map<String, dynamic>> get _interviews =>
      _firestore.collection(FirestoreCollections.interviews);

  Stream<List<InterviewDocument>> watchOfStudent(String studentId) => _interviews
      .where('studentId', isEqualTo: studentId)
      .orderBy('scheduledAt')
      .snapshots()
      .map(_documents);

  Stream<List<InterviewDocument>> watchOfApplication(InterviewFilter filter) =>
      _ofApplication(filter).snapshots().map(_documents);

  Future<List<InterviewDocument>> fetchOfApplication(InterviewFilter filter) async =>
      _documents(await _ofApplication(filter).get(_fromServer));

  /// Doküman yoksa null.
  Future<Map<String, dynamic>?> fetchById(String interviewId) async =>
      (await _interviews.doc(interviewId).get(_fromServer)).data();

  /// Yalnızca eşitlik koşulu vardır, bu yüzden bileşik indeks gerekmez; sıralama repository'dedir.
  Query<Map<String, dynamic>> _ofApplication(InterviewFilter filter) {
    var query = _interviews.where('applicationId', isEqualTo: filter.applicationId);
    if (filter.companyId case final companyId?) query = query.where('companyId', isEqualTo: companyId);
    if (filter.studentId case final studentId?) query = query.where('studentId', isEqualTo: studentId);
    return query;
  }

  static List<InterviewDocument> _documents(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      [for (final doc in snapshot.docs) (id: doc.id, data: doc.data())];
}

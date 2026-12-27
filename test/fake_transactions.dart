import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/utils/batch_writer.dart';

/// Sahte transaction: [documents]'tan okur, yazılanları [writes]'ta toplar. İşlem hata verirse
/// gerçekteki gibi hiçbir yazma kalmaz.
class FakeTransactions implements TransactionRunner, TransactionScope {
  final documents = <String, Map<String, dynamic>>{};
  final writes = <String, Map<String, Object?>>{};
  Object? readError;

  @override
  Future<void> run(Future<void> Function(TransactionScope transaction) action) async {
    try {
      await action(this);
    } catch (_) {
      writes.clear();
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> get(String collectionPath, String docId) async {
    expect(writes, isEmpty, reason: 'Firestore\'da okumalar yazmalardan önce yapılmalıdır.');
    if (readError != null) throw readError!;
    return documents['$collectionPath/$docId'];
  }

  @override
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false}) {
    writes['$collectionPath/${docId ?? 'auto'}'] = data;
    return docId ?? 'auto';
  }

  @override
  void update(String collectionPath, String docId, Map<String, Object?> data) =>
      writes['$collectionPath/$docId'] = data;

  @override
  void delete(String collectionPath, String docId) => fail('Bu işlemlerde kayıt silinmez.');
}

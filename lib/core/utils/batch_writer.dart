/// Toplu (atomik) yazma işlemi için soyutlama.
///
/// domain katmanındaki repository arayüzleri Firestore'un `WriteBatch` tipine bağımlı olmasın diye
/// bu arayüzü kullanır (Dependency Inversion). Firestore implementasyonu:
/// `core/data/firestore_batch_writer.dart`.
///
/// Örnek: başvuru + durum geçmişi + bildirim tek batch'te yazılır (docs/04 §5 DB-03).
abstract interface class BatchWriter {
  /// [docId] null ise otomatik ID üretilir; üretilen ID döner.
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false});

  void update(String collectionPath, String docId, Map<String, Object?> data);

  void delete(String collectionPath, String docId);

  Future<void> commit();
}

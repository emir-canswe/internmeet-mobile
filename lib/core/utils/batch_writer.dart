/// Toplu yazmaya eklenebilen işlemler. Bildirim ve işlem kaydı gibi "yalnızca ekleyen" sınıflar bunu
/// alır; böylece hem [BatchWriter] hem [TransactionScope] ile çalışırlar (Interface Segregation).
abstract interface class WriteOperations {
  /// [docId] null ise otomatik ID üretilir; üretilen ID döner.
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false});

  void update(String collectionPath, String docId, Map<String, Object?> data);

  void delete(String collectionPath, String docId);
}

/// Toplu (atomik) yazma işlemi için soyutlama.
///
/// domain katmanındaki repository arayüzleri Firestore'un `WriteBatch` tipine bağımlı olmasın diye
/// bu arayüzü kullanır (Dependency Inversion). Firestore implementasyonu:
/// `core/data/firestore_batch_writer.dart`.
///
/// Örnek: şirket kaydı + yetkili kaydı + kullanıcı tek batch'te yazılır (COMP-R1).
abstract interface class BatchWriter implements WriteOperations {
  Future<void> commit();
}

/// Transaction içindeki okuma ve yazmalar. Bütün okumalar yazmalardan önce yapılmalıdır.
abstract interface class TransactionScope implements WriteOperations {
  /// Doküman yoksa null.
  Future<Map<String, dynamic>?> get(String collectionPath, String docId);
}

/// "Önce oku, sonra okuduğuna göre yaz" işlemleri (ör. kontenjan kontrolü, DB-02). Okunan doküman bu
/// arada değişirse Firestore işlemi baştan çalıştırır; iki kişi aynı anda son kontenjanı dolduramaz.
abstract interface class TransactionRunner {
  Future<void> run(Future<void> Function(TransactionScope transaction) action);
}

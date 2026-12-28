import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/stream_extensions.dart';

/// Henüz oluşturulmamış olabilen dokümanı dinler; yoksa null yayınlar.
///
/// Firestore ilk yanıtı telefondaki kopyadan verebilir. Oradan gelen "yok" bilgisi güvenilir değildir:
/// sunucunun onayı [offlineAfter] kadar beklenir, gelmezse bağlantı hatası verilir. Onay da "yok" olduğunda
/// veri değişmediği için, ikinci yanıtın gelmesi `includeMetadataChanges` olmadan mümkün değildir.
Stream<Map<String, dynamic>?> watchOptionalDocument(
  DocumentReference<Map<String, dynamic>> reference, {
  Duration offlineAfter = const Duration(seconds: 3),
}) =>
    reference.snapshots(includeMetadataChanges: true).switchMap((snapshot) {
      if (snapshot.exists || !snapshot.metadata.isFromCache) return Stream.value(snapshot.data());
      return Stream.fromFuture(Future.delayed(
        offlineAfter,
        () => throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      ));
    });

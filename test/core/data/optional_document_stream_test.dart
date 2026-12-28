import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/data/optional_document_stream.dart';
import 'package:mocktail/mocktail.dart';

typedef _Json = Map<String, dynamic>;

// ignore: subtype_of_sealed_class
class _MockReference extends Mock implements DocumentReference<_Json> {}

// ignore: subtype_of_sealed_class
class _MockSnapshot extends Mock implements DocumentSnapshot<_Json> {}

class _MockMetadata extends Mock implements SnapshotMetadata {}

void main() {
  late StreamController<DocumentSnapshot<_Json>> snapshots;
  late List<Object?> received;
  setUp(() {
    snapshots = StreamController();
    received = [];
    final reference = _MockReference();
    when(() => reference.snapshots(includeMetadataChanges: true)).thenAnswer((_) => snapshots.stream);
    final subscription = watchOptionalDocument(reference, offlineAfter: const Duration(milliseconds: 40))
        .listen(received.add, onError: (Object error) => received.add((error as FirebaseException).code));
    addTearDown(subscription.cancel);
  });

  void emit(_Json? data, {required bool isFromCache}) {
    final snapshot = _MockSnapshot();
    final metadata = _MockMetadata();
    when(() => metadata.isFromCache).thenReturn(isFromCache);
    when(() => snapshot.metadata).thenReturn(metadata);
    when(() => snapshot.exists).thenReturn(data != null);
    when(snapshot.data).thenReturn(data);
    snapshots.add(snapshot);
  }

  Future<void> wait() => Future<void>.delayed(const Duration(milliseconds: 80));

  test('telefondaki "yok" bilgisini sunucu onaylayınca hata değil null gelir', () async {
    emit(null, isFromCache: true);
    await pumpEventQueue();
    expect(received, isEmpty);
    emit(null, isFromCache: false);
    await wait();
    expect(received, [null]);
  });

  test('sunucu yanıt vermezse bağlantı hatası, sonra bağlantı gelirse veri', () async {
    emit(null, isFromCache: true);
    await wait();
    expect(received, ['unavailable']);
    emit({'phone': '1'}, isFromCache: false);
    await pumpEventQueue();
    expect(received.last, {'phone': '1'});
  });

  test('telefonda kayıtlı doküman bağlantı beklemeden gösterilir', () async {
    emit({'phone': '1'}, isFromCache: true);
    await pumpEventQueue();
    expect(received, [
      {'phone': '1'},
    ]);
  });
}

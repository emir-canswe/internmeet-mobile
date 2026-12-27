import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/batch_writer.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/notification/data/datasources/notification_remote_data_source.dart';
import 'package:internmeet_mobile/features/notification/data/repositories/notification_repository_impl.dart';
import 'package:internmeet_mobile/features/notification/domain/entities/notification_type.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements NotificationRemoteDataSource {}

class _MockBatch extends Mock implements BatchWriter {}

void main() {
  late _MockRemote remote;
  late _MockBatch batch;
  late NotificationRepositoryImpl repository;
  setUp(() {
    remote = _MockRemote();
    batch = _MockBatch();
    when(() => batch.commit()).thenAnswer((_) async {});
    repository = NotificationRepositoryImpl(remote, () => batch);
  });

  test('tümünü okundu işaretle: okunmamış kalmayana kadar parça parça yazar (T-NOT-02)', () async {
    const size = NotificationRepositoryImpl.batchSize;
    final unread = [for (var i = 0; i < size + 5; i++) 'n$i'];
    when(() => remote.fetchUnreadIds('u1', limit: size)).thenAnswer((_) async => unread.take(size).toList());
    when(() => batch.update('notifications', any(), {'isRead': true}))
        .thenAnswer((call) => unread.remove(call.positionalArguments[1]));
    expect(await repository.markAllAsRead('u1'), isA<Success<void>>());
    expect(unread, isEmpty);
    verify(() => batch.commit()).called(2);
  });

  test('okunmamış yoksa hiçbir şey yazılmaz', () async {
    when(() => remote.fetchUnreadIds('u1', limit: any(named: 'limit'))).thenAnswer((_) async => []);
    expect(await repository.markAllAsRead('u1'), isA<Success<void>>());
    verifyNever(() => batch.commit());
  });

  test('okundu yapmada yalnızca isRead yazılır; hata Failure olur', () async {
    await repository.markAsRead('n1');
    verify(() => batch.update('notifications', 'n1', {'isRead': true})).called(1);

    when(() => batch.commit()).thenThrow(FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'));
    final result = await repository.delete('n1');
    verify(() => batch.delete('notifications', 'n1')).called(1);
    expect(result, isA<Error<void>>().having((e) => e.failure, 'failure', isA<NetworkFailure>()));
  });

  test('okuma: alanlar çevrilir, tanınmayan tür uygulamayı çökertmez', () async {
    when(() => remote.watch('u1', limit: 30)).thenAnswer((_) => Stream.value([
          (
            id: 'n1',
            data: {
              'userId': 'u1', 'type': 'interview', 'title': 'Başlık', 'body': 'Metin', //
              'relatedType': 'interview', 'relatedId': 'i1', 'isRead': true,
              'createdBy': 'o1', 'createdAt': Timestamp.fromDate(DateTime(2026, 12, 27)),
            },
          ),
          (id: 'n2', data: {'type': 'yeni_tur'}),
        ]));
    final [first, second] = await repository.watch('u1', limit: 30).first;
    expect((first.id, first.type, first.relatedType, first.isRead, first.createdAt),
        ('n1', NotificationType.interview, NotificationRelatedType.interview, true, DateTime(2026, 12, 27)));
    expect((second.type, second.relatedType, second.isRead), (NotificationType.system, null, false));
  });
}

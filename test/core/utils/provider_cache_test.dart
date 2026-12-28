import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/core/utils/provider_cache.dart';

/// Oturumu test içinde değiştirebilmek için.
class _User extends Notifier<String?> {
  @override
  String? build() => 'u1';

  void set(String? id) => state = id;
}

final _userProvider = NotifierProvider<_User, String?>(_User.new);

/// Riverpod, dinleyeni kalmayan provider'ı hemen değil, bir sonraki turda kapatır.
const _disposeDelay = Duration(milliseconds: 1);

void main() {
  late int opened;
  late int closed;
  late StreamController<String> source;

  final dataProvider = StreamProvider.autoDispose<String>((ref) {
    final userId = ref.watch(sessionProvider.select((session) => session.userId));
    opened++;
    source = StreamController<String>(onCancel: () => closed++);
    source.add('veri-$userId');
    return ref.cached(source.stream);
  }, retry: (_, _) => null);

  setUp(() => opened = closed = 0);

  ProviderContainer createContainer() {
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWith((ref) => Session(role: AppRole.student, userId: ref.watch(_userProvider))),
    ]);
    addTearDown(container.dispose);
    return container;
  }

  /// Ekranı açıp kapatır: dinler, ilk değeri bekler, bırakır.
  Future<void> visit(WidgetTester tester, ProviderContainer container) async {
    final screen = container.listen(dataProvider, (_, _) {});
    await tester.pump();
    screen.close();
    await tester.pump(_disposeDelay);
  }

  testWidgets('sekmeye geri dönünce veri hazırdır, yeniden istenmez', (tester) async {
    final container = createContainer();
    await visit(tester, container);

    final screen = container.listen(dataProvider, (_, _) {});
    expect(screen.read().value, 'veri-u1');
    expect(opened, 1);

    source.add('yeni');
    await tester.pump();
    expect(screen.read().value, 'yeni', reason: 'geri dönünce canlı dinleme sürer');
  });

  testWidgets('oturum değişince eski kullanıcının verisi görünmez', (tester) async {
    final container = createContainer();
    await visit(tester, container);

    container.read(_userProvider.notifier).set('u2');
    await tester.pump(_disposeDelay);
    expect(closed, 1);

    final screen = container.listen(dataProvider, (_, _) {});
    expect(screen.read().value, isNull);
    await tester.pump();
    expect(screen.read().value, 'veri-u2');
  });

  testWidgets('hata saklanmaz; ekrana dönünce yeniden denenir', (tester) async {
    final container = createContainer();
    final screen = container.listen(dataProvider, (_, _) {});
    await tester.pump();
    source.addError('bağlantı yok');
    await tester.pump();
    expect(screen.read().hasError, isTrue);
    screen.close();
    await tester.pump(_disposeDelay);

    container.listen(dataProvider, (_, _) {});
    expect(opened, 2);
  });
}

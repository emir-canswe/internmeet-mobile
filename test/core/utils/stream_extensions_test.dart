import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/utils/stream_extensions.dart';

void main() {
  test('switchMap yeni değer gelince eski stream\'i bırakır', () async {
    final outer = StreamController<String>();
    final inner = {'a': StreamController<int>(), 'b': StreamController<int>()};
    final received = <int>[];
    final sub = outer.stream.switchMap((k) => inner[k]!.stream).listen(received.add);

    outer.add('a');
    await pumpEventQueue();
    inner['a']!.add(1);
    await pumpEventQueue();
    outer.add('b');
    await pumpEventQueue();
    expect(inner['a']!.hasListener, isFalse);
    inner['b']!.add(2);
    await pumpEventQueue();
    expect(received, [1, 2]);

    await sub.cancel();
    expect(inner['b']!.hasListener, isFalse);
    expect(outer.hasListener, isFalse);
  });

  test('combineLatest hepsinden değer gelince başlar, sonra her değişikliği yayınlar', () async {
    final a = StreamController<int?>();
    final b = StreamController<int?>();
    final received = <List<int?>>[];
    final sub = combineLatest<int?>([a.stream, b.stream]).listen(received.add);

    a.add(null);
    await pumpEventQueue();
    expect(received, isEmpty);
    b.add(1);
    await pumpEventQueue();
    a.add(2);
    await pumpEventQueue();
    expect(received, [
      [null, 1],
      [2, 1],
    ]);

    await sub.cancel();
    expect(a.hasListener || b.hasListener, isFalse);
  });
}

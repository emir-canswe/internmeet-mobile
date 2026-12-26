import 'dart:async';

extension SwitchMapExtension<T> on Stream<T> {
  /// Her yeni değerde önceki iç stream'i bırakıp yenisini dinler.
  /// Örnek: kullanıcı değişince eski kullanıcının dokümanını dinlemeyi bırakmak.
  Stream<R> switchMap<R>(Stream<R> Function(T value) convert) {
    late final StreamController<R> controller;
    StreamSubscription<T>? outer;
    StreamSubscription<R>? inner;

    controller = StreamController<R>(
      onListen: () {
        outer = listen(
          (value) {
            inner?.cancel();
            inner = convert(value).listen(controller.add, onError: controller.addError);
          },
          onError: controller.addError,
        );
      },
      onCancel: () async {
        await inner?.cancel();
        await outer?.cancel();
      },
    );
    return controller.stream;
  }
}

/// Bütün stream'lerin son değerlerini liste olarak yayınlar; ilk yayın için hepsinden bir değer beklenir.
/// Örnek: CV'nin profil dokümanı ile alt koleksiyonlarını tek ekranda birleştirmek.
Stream<List<T>> combineLatest<T>(List<Stream<T>> streams) {
  late final StreamController<List<T>> controller;
  final latest = <int, T>{};
  var subscriptions = <StreamSubscription<T>>[];

  controller = StreamController<List<T>>(
    onListen: () {
      subscriptions = [
        for (final (index, stream) in streams.indexed)
          stream.listen(
            (value) {
              latest[index] = value;
              if (latest.length < streams.length) return;
              controller.add([for (var i = 0; i < streams.length; i++) latest[i] as T]);
            },
            onError: controller.addError,
          ),
      ];
    },
    onCancel: () => Future.wait([for (final subscription in subscriptions) subscription.cancel()]),
  );
  return controller.stream;
}

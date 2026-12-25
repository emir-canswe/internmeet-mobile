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

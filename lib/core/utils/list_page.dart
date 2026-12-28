/// Sayfa sayfa okunan bir listenin tek sayfası (NFR-05).
class ListPage<T> {
  const ListPage(this.items, {this.nextCursor});

  final List<T> items;

  /// Sonraki sayfanın başlayacağı yer; başka kayıt yoksa null. İçeriğini yalnızca data katmanı bilir,
  /// böylece domain Firestore'a bağlanmaz.
  final Object? nextCursor;
}

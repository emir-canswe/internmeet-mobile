import 'posting.dart';

/// İlan listesinin bir sayfası (FR-SRCH-04).
class PostingPage {
  const PostingPage(this.postings, {this.nextCursor});

  final List<Posting> postings;

  /// Sonraki sayfanın başlayacağı yer; başka ilan yoksa null. İçeriğini yalnızca data katmanı bilir,
  /// böylece domain Firestore'a bağlanmaz.
  final Object? nextCursor;
}

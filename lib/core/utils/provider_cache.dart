import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session.dart';

/// Ana sekmelerin canlı verisini oturum boyunca hazır tutar: sekme değiştirip dönünce
/// veri sunucudan yeniden beklenmez (NFR-05).
extension ProviderCache on Ref {
  /// Ekran kapansa da [source] dinlenmeye devam eder, son değer hazır bekler.
  /// Oturum değişince hemen bırakılır; bir kullanıcının verisi sonrakine görünmez.
  /// Hata saklanmaz; ekrana dönünce yeniden denenir.
  Stream<T> cached<T>(Stream<T> source) {
    final link = keepAlive();
    // Provider beklemedeyken kendi dinlemeleri de durur; bu yüzden oturum container üzerinden izlenir.
    final session = container.listen(sessionProvider.select((session) => session.userId), (_, _) => link.close());
    onDispose(session.close);
    return source.handleError((Object error) {
      link.close();
      throw error; // aynı nesne fırlatılınca Dart ilk hata izini korur
    });
  }
}

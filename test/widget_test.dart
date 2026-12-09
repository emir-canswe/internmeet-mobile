import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';

void main() {
  testWidgets('Misafir kullanıcı açılışta ilan listesine yönlenir (S01 → S06)', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();
    expect(find.text('İlanlar'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsOneWidget);
  });
}

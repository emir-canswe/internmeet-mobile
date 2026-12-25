import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/widgets/startup_error_app.dart';

void main() {
  testWidgets('Açılış hatasında mesaj görünür, "Tekrar dene" yeniden başlatır', (tester) async {
    var retries = 0;
    await tester.pumpWidget(StartupErrorApp(onRetry: () => retries++));
    expect(find.textContaining('Uygulama başlatılamadı'), findsOneWidget);
    await tester.tap(find.text('Tekrar dene'));
    expect(retries, 1);
  });
}

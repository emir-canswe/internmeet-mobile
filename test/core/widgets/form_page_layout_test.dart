import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/theme/app_theme.dart';
import 'package:internmeet_mobile/core/widgets/app_text_field.dart';
import 'package:internmeet_mobile/core/widgets/form_page_layout.dart';

void main() {
  const screen = Size(360, 720);
  const navigationBar = 48.0; // üç tuşlu gezinme çubuğu
  const keyboard = 300.0;

  /// Ekrana sığmayan uzun form; yalnızca ilk alan zorunlu.
  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: navigationBar);
    tester.view.viewPadding = const FakeViewPadding(bottom: navigationBar);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: FormPageLayout(
          isLoading: false,
          onSave: () async => null,
          onSaved: () {},
          onLeave: () {},
          fieldsBuilder: (enabled) => [
            AppTextField(label: 'Alan 0', validator: (value) => value!.isEmpty ? 'Boş bırakılamaz.' : null),
            for (var i = 1; i < 12; i++) AppTextField(label: 'Alan $i'),
          ],
        ),
      ),
    ));
  }

  final save = find.widgetWithText(FilledButton, 'Kaydet');

  testWidgets('uzun formda kaydet butonu kaydırmadan görünür, gezinme çubuğunun altında kalmaz', (tester) async {
    await open(tester);
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(screen.height - navigationBar));
  });

  testWidgets('klavye açıkken buton klavyenin üstünde durur', (tester) async {
    await open(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
    tester.view.padding = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(screen.height - keyboard));
    expect(tester.getRect(save).top, greaterThan(0));
  });

  testWidgets('hatada ilk hatalı alana kaydırılır ve mesaj butonu kapatmaz', (tester) async {
    await open(tester);
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    final field = find.widgetWithText(TextFormField, 'Alan 0');
    expect(tester.getRect(field).bottom, lessThan(0));

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(tester.getRect(field).top, greaterThanOrEqualTo(0));
    expect(find.text('Boş bırakılamaz.'), findsOneWidget);
    final message = find.ancestor(of: find.text('Lütfen işaretli alanları düzeltin.'), matching: find.byType(Material));
    expect(tester.getRect(message.first).bottom, lessThanOrEqualTo(tester.getRect(save).top));
  });
}

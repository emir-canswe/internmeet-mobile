import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/main.dart';

/// Ekranı kullanıcı gibi kullanan yardımcı. Veri ağdan geldiği için sabit süre yerine
/// aranan şey görünene kadar beklenir.
class Robot {
  const Robot(this.tester);

  final WidgetTester tester;

  static const password = 'Deneme1234';
  static const _timeout = Duration(seconds: 25);

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder menu(String label) => find.descendant(
      of: find.byWidgetPredicate((widget) => widget is NavigationBar || widget is NavigationRail),
      matching: find.text(label));

  Future<void> openApp() async {
    await FirebaseAuth.instance.signOut(); // önceki senaryo yarıda kaldıysa oturumu açık kalmasın
    await tester.pumpWidget(buildApp());
    await see(find.text('Giriş Yap')); // misafir ilan listesiyle açılır
  }

  Future<void> see(Finder finder) => _until(() => finder.evaluate().isNotEmpty, 'görünmedi: $finder');

  Future<void> gone(Finder finder) => _until(() => finder.evaluate().isEmpty, 'kaybolmadı: $finder');

  Future<void> _until(bool Function() isDone, String message) async {
    final watch = Stopwatch()..start();
    while (!isDone()) {
      if (watch.elapsed > _timeout) {
        final texts = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).nonNulls.join(' | ');
        fail('$message\nEkrandaki yazılar: $texts');
      }
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.pump(const Duration(milliseconds: 400)); // geçiş animasyonu bitsin
  }

  Future<void> tap(Finder finder) async {
    await see(finder);
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(finder.first);
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> type(String label, String text) async {
    await see(field(label));
    await tester.ensureVisible(field(label).first);
    await tester.enterText(field(label).first, text);
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Aramalı liste (şehir, sektör, üniversite).
  Future<void> pickFromList(String label, String name) async {
    await tap(find.text(label));
    await see(find.byType(ListTile)); // liste yüklendi; aranan kayıt aşağıda kalmış olabilir
    await tester.enterText(find.byType(TextField).last, name);
    await tester.pump(const Duration(milliseconds: 300));
    await tap(find.widgetWithText(ListTile, name));
  }

  Future<void> pickFromDropdown(String label, String value) async {
    await tap(find.text(label));
    await see(find.text(value));
    await tester.tap(find.text(value).last);
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> confirm(String label) =>
      tap(find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, label)));

  Future<void> register({required String name, required String email, bool isCompany = false}) async {
    await tap(find.text('Giriş Yap'));
    if (isCompany) {
      await tap(find.text('Şirket'));
      await tap(find.text('Şirketini kaydet')); // "Şirketim" kartı seçili gelir
    } else {
      await tap(find.text('Kayıt ol'));
      await tap(find.text('Öğrenciyim'));
    }
    await type('Ad soyad', name);
    await type('E-posta', email);
    await type('Şifre', password);
    await type('Şifre tekrar', password);
    await tap(find.byType(Checkbox));
    await tap(find.widgetWithText(FilledButton, 'Kayıt Ol'));
  }

  /// Giriş ekranı açıkken çağrılır.
  Future<void> login(String email, {String password = Robot.password, bool isCompany = false}) async {
    if (isCompany) await tap(find.text('Şirket'));
    await type(isCompany ? 'Şirket yetkilisinin e-postası' : 'E-posta', email);
    await type('Şifre', password);
    await tap(find.widgetWithText(FilledButton, 'Giriş Yap'));
    await see(menu('Ana Sayfa'));
  }

  Future<void> logout() async {
    await tap(find.byTooltip('Ayarlar'));
    await tap(find.widgetWithText(OutlinedButton, 'Çıkış yap'));
    await confirm('Çıkış yap');
    await see(find.widgetWithText(FilledButton, 'Giriş Yap'));
  }
}

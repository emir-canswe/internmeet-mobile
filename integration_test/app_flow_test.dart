// Uçtan uca senaryolar (Prompt 18): gerçek ekranlar, gerçek repository'ler ve gerçek güvenlik kuralları.
// Yalnızca bilgisayardaki Firebase emulator'ünde çalışır, canlı projeye dokunmaz.
//
// ÇALIŞTIRMA:
//   1) firebase emulators:start
//   2) dart run tool/seed/seed_firestore.dart --emulator
//   3) adb reverse tcp:9099 tcp:9099 && adb reverse tcp:8080 tcp:8080
//   4) flutter test integration_test --dart-define=USE_EMULATOR=true
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:internmeet_mobile/core/di/firebase_emulators.dart';
import 'package:internmeet_mobile/core/widgets/app_date_field.dart';
import 'package:internmeet_mobile/main.dart';

import 'robot.dart';

/// Seed script'inin emulator'de oluşturduğu admin.
const _adminEmail = 'admin@internmeet.test';
const _adminPassword = 'emulator-admin-1';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Testler tekrar çalıştırılınca e-postalar çakışmasın.
  final run = DateTime.now().millisecondsSinceEpoch;
  final careerEmail = 'kariyer$run@test.com';
  final companyEmail = 'sirket$run@test.com';
  final studentEmail = 'ogrenci$run@test.com';
  final companyName = 'Mavi Yazılım $run';
  final postingTitle = 'Flutter Stajyeri $run';

  setUpAll(() async {
    if (!useEmulator) fail('Bu testler yalnızca emulator ile çalışır: --dart-define=USE_EMULATOR=true');
    await startServices();
  });

  testWidgets('C: admin rolü değiştirir, kullanıcının menüsü değişir (FR-ADM-01, FR-ADM-02)', (tester) async {
    final robot = Robot(tester);
    await robot.openApp();
    await robot.register(name: 'Deniz Kariyer', email: careerEmail);
    await robot.see(find.text('CV Profili')); // öğrenci kaydından sonra CV açılır (S03)
    expect(robot.menu('Onaylar'), findsNothing);
    await robot.logout();

    await robot.login(_adminEmail, password: _adminPassword);
    await robot.tap(robot.menu('Kullanıcılar'));
    await robot.see(find.byType(TextField));
    await tester.enterText(find.byType(TextField), careerEmail);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await robot.tap(find.text('Deniz Kariyer'));
    await robot.pickFromDropdown('Rol', 'Kariyer Merkezi');
    await robot.tap(find.text('Rolü değiştir'));
    await robot.confirm('Değiştir');
    await robot.see(find.text('Rol değiştirildi.'));
    await robot.logout();

    await robot.login(careerEmail);
    await robot.see(robot.menu('Onaylar'));
    await robot.logout();
  });

  testWidgets('B1: şirket kaydolur, giriş yapar, onaylanınca ilan yayınlar (FR-COMP-01, FR-POST-01)', (tester) async {
    final robot = Robot(tester);
    await robot.openApp();
    await robot.register(name: 'Ece Yetkili', email: companyEmail, isCompany: true);
    await robot.type('Şirket adı', companyName);
    await robot.type('Vergi numarası', '1234567890');
    await robot.pickFromList('Sektör', 'Yazılım');
    await robot.pickFromList('Şehir', 'Ankara');
    await robot.type('Adres', 'Çankaya');
    await robot.pickFromDropdown('Çalışan sayısı', '11-50');
    await robot.type('Açıklama', 'Mobil uygulamalar geliştiren bir ekibiz.');
    await robot.type('Sizin unvanınız', 'İK Uzmanı');
    await robot.tap(find.text('Onaya gönder'));
    await robot.see(find.text('Onay bekleniyor'));
    await robot.logout();

    // Şirket girişi: onaydan önce "Yeni ilan" kapalıdır (FR-COMP-04).
    await robot.login(companyEmail, isCompany: true);
    await robot.see(robot.menu('Şirketim'));
    await robot.see(find.text('Onay bekleniyor'));
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Yeni ilan')).onPressed, isNull);
    await robot.logout();

    await robot.login(careerEmail);
    await robot.tap(robot.menu('Onaylar'));
    await robot.tap(find.text(companyName));
    await robot.tap(find.widgetWithText(FilledButton, 'Onayla'));
    await robot.see(find.text('Şirket onaylandı.'));
    await robot.logout();

    await robot.login(companyEmail, isCompany: true);
    await robot.gone(find.text('Onay bekleniyor'));
    await robot.tap(find.widgetWithText(FilledButton, 'Yeni ilan'));
    await robot.type('Başlık', postingTitle);
    await robot.type('Açıklama', 'Mobil ekibimizle Flutter uygulamaları geliştirecek stajyer arıyoruz.');
    await robot.pickFromDropdown('Çalışma şekli', 'Hibrit');
    await robot.pickFromDropdown('Staj türü', 'Zorunlu staj');
    await robot.type('Süre (hafta)', '8');
    await robot.type('Kontenjan', '2');
    await robot.tap(find.text('Son başvuru tarihi'));
    await robot.tap(find.text('Tamam'));
    await robot.tap(find.text('Yayınla'));
    await robot.see(find.text(postingTitle));
    await robot.logout();
  });

  testWidgets('A: öğrenci CV doldurur, başvurur, "Beklemede" görür (FR-CV-01, FR-APP-01, FR-APP-03)', (tester) async {
    final robot = Robot(tester);
    await robot.openApp();
    await robot.register(name: 'Ali Öğrenci', email: studentEmail);
    final add = find.widgetWithText(FilledButton, 'Ekle');
    await robot.tap(add);
    await robot.type('Telefon', '0555 111 22 33');
    await robot.type('Bölüm', 'Bilgisayar Mühendisliği');
    await robot.tap(find.widgetWithText(AppDateField, 'Doğum tarihi'));
    await robot.tap(find.text('Tamam'));
    await robot.pickFromList('Şehir', 'Ankara');
    await robot.pickFromList('Üniversite', 'Orta Doğu Teknik Üniversitesi');
    await robot.pickFromDropdown('Sınıf', '3. sınıf');
    await robot.tap(find.text('Kaydet'));
    await robot.see(find.text('%30'));

    await robot.tap(add); // kişisel bilgiler doldu; sıradaki "Ekle" eğitimdir
    await robot.type('Okul adı', 'ODTÜ');
    await robot.type('Bölüm', 'Bilgisayar Mühendisliği');
    await robot.pickFromDropdown('Derece', 'Lisans');
    await robot.tap(find.text('Başlangıç tarihi'));
    await robot.tap(find.text('Tamam'));
    await robot.tap(find.byType(Switch));
    await robot.tap(find.text('Kaydet'));
    await robot.see(find.text('%50'));

    await robot.tap(robot.menu('İlanlar'));
    await robot.tap(find.text(postingTitle));
    await robot.see(find.text('2/2'));
    await robot.tap(find.widgetWithText(FilledButton, 'Başvur'));
    await robot.tap(find.text('Başvuruyu gönder'));
    await robot.see(find.text('Başvuruldu – Beklemede'));
    await robot.tap(find.byType(BackButton)); // detay sayfasında alt menü yoktur
    await robot.tap(robot.menu('Başvurular'));
    await robot.see(find.text('Beklemede'));
    await robot.logout();
  });

  testWidgets('B2: şirket başvuruyu kabul eder, kontenjan düşer (FR-APP-06, FR-APP-07)', (tester) async {
    final robot = Robot(tester);
    await robot.openApp();
    await robot.tap(find.text('Giriş Yap'));
    await robot.login(companyEmail, isCompany: true);
    await robot.tap(robot.menu('Başvurular'));
    await robot.tap(find.text('Ali Öğrenci'));
    await robot.see(find.text('ODTÜ')); // başvuran öğrencinin CV'si açılır
    await robot.tap(find.text('İncelemeye al'));
    await robot.see(find.byType(SnackBar));
    await robot.gone(find.byType(SnackBar)); // mesaj, alttaki butonların önünde birkaç saniye durur
    await robot.tap(find.text('Kabul et'));
    await robot.confirm('Kabul et');
    await robot.see(find.text('Kabul Edildi'));
    await robot.tap(find.byTooltip('Ayarlar'));
    await robot.tap(find.widgetWithText(OutlinedButton, 'Çıkış yap'));
    await robot.confirm('Çıkış yap');

    await robot.login(studentEmail);
    await robot.tap(robot.menu('İlanlar'));
    await robot.tap(find.text(postingTitle));
    await robot.see(find.text('1/2'));
    await robot.see(find.text('Başvuruldu – Kabul Edildi'));
    await robot.logout();
  });

  testWidgets('D: rol, yetki ve hesap değişikliği açık oturuma anında yansır (FR-ADM-04, FR-AUTH-08)', (tester) async {
    final robot = Robot(tester);
    // Admin ikinci bir Firebase oturumundan yazar; öğrencinin uygulaması bu sırada açık kalır.
    final adminApp = await Firebase.initializeApp(name: 'admin', options: Firebase.app().options);
    final adminAuth = FirebaseAuth.instanceFor(app: adminApp);
    await adminAuth.useAuthEmulator('127.0.0.1', 9099, automaticHostMapping: false);
    final adminDb = FirebaseFirestore.instanceFor(app: adminApp)
      ..useFirestoreEmulator('127.0.0.1', 8080, automaticHostMapping: false);
    await adminAuth.signInWithEmailAndPassword(email: _adminEmail, password: _adminPassword);
    final now = FieldValue.serverTimestamp();
    final studentRole = adminDb.doc('roles/student');

    await robot.openApp();
    await robot.tap(find.text('Giriş Yap'));
    await robot.login(studentEmail);
    final studentDoc = adminDb.doc('users/${FirebaseAuth.instance.currentUser!.uid}');

    await robot.tap(robot.menu('İlanlar'));
    await robot.see(find.byTooltip('Kaydet'));
    await studentRole.update({'permissionIds': FieldValue.arrayRemove(['saved.create']), 'updatedAt': now});
    await robot.gone(find.byTooltip('Kaydet'));
    await studentRole.update({'permissionIds': FieldValue.arrayUnion(['saved.create']), 'updatedAt': now});
    await robot.see(find.byTooltip('Kaydet'));

    await studentDoc.update({'role': 'career_center', 'updatedAt': now});
    await robot.see(robot.menu('Onaylar'));
    await studentDoc.update({'role': 'student', 'updatedAt': now});
    await robot.gone(robot.menu('Onaylar'));

    await studentDoc.update({'isActive': false, 'updatedAt': now});
    await robot.see(find.text('Giriş Yap')); // oturum kapandı
    await studentDoc.update({'isActive': true, 'updatedAt': now});
  });
}

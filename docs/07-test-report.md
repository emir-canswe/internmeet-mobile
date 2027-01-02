# 07 - Test Raporu

**Tarih:** 31 Aralık 2026 · **Kapsam:** Prompt 00–18

## 1. Özet

| Test türü | Sayı | Sonuç | Nasıl çalıştırılır |
|---|---|---|---|
| Birim ve ekran testleri | 429 | Hepsi geçti | `flutter test` |
| Güvenlik kuralı testleri | 66 (`06` §7'deki 20 senaryonun 20'si dahil) | Hepsi geçti | `test/rules/README.md` |
| Uçtan uca senaryolar | 5 | Hepsi geçti (tarayıcıda, bkz. §2) | Ana `README.md` |
| Kod analizi | – | Hatasız | `dart analyze` |

Modül dokümanlarındaki 67 `T-*` testinin hepsinin karşılığı var.

## 2. Uçtan Uca Senaryolar (`integration_test/app_flow_test.dart`)

Gerçek ekranlar, gerçek repository'ler ve gerçek güvenlik kuralları Firebase emulator'ünde birlikte çalışır.

| Senaryo | Adımlar | Sonuç |
|---|---|---|
| C | Öğrenci kaydolur → admin arar, rolünü Kariyer Merkezi yapar → kullanıcı girince menüsü değişmiştir | Geçti |
| B1 | Şirket kaydolur → şirket girişi yapar, "Yeni ilan" kapalıdır → kariyer merkezi onaylar → şirket ilan yayınlar | Geçti |
| A | Öğrenci kaydolur → CV'sini doldurur → ilana başvurur → "Beklemede" görür | Geçti |
| B2 | Şirket adayın CV'sini görür, incelemeye alır, kabul eder → kalan kontenjan 2'den 1'e düşer | Geçti |
| D | Öğrencinin uygulaması açıkken admin yetkisini, rolünü ve hesabını değiştirir → buton, menü ve oturum anında değişir | Geçti |

> **Nerede çalıştırıldı:** O gün telefon bağlı olmadığı için senaryolar uygulamanın geçici bir web kopyasıyla Chrome'da
> çalıştırıldı. Uygulama kodu aynıydı; yalnızca Firebase ayar dosyası emulator için değiştirildi. **Android telefonda
> henüz çalıştırılmadı.**

## 3. Testlerde Bulunan ve Düzeltilen Hata

**CV'si boş öğrencide "İnternet bağlantınızı kontrol edin" hatası (Senaryo A).** Firestore ilk yanıtı cihazdaki kopyadan
"kayıt yok" diye veriyor, sunucu da aynısını söyleyince ikinci bir bildirim göndermiyordu; ekran hatada takılı kalıyordu.
Artık sunucunun onayı bekleniyor. Düzeltme: `lib/core/data/optional_document_stream.dart`, testi:
`test/core/data/optional_document_stream_test.dart` (CV-R8).

## 4. Geçmeyen veya Eksik Kalanlar

| Konu | Durum | Öneri |
|---|---|---|
| FR-AUTH-05: oturumun korunması | Firebase Auth sağlıyor; uygulamayı kapatıp açma otomatik denenmedi | Telefonda elle denemek |
| FR-AUTH-04: sıfırlama e-postası | Ekran ve istek test edildi; gerçek e-postanın geldiği denenmedi | Gerçek hesapla elle denemek |
| Canlı Firebase projesi | Kurallar, indeksler, başlangıç ve demo verileri yüklü; 2 Ocak 2027'de telefonda giriş, ilan yayınlama, arama, CV'ye eğitim ekleme, başvuru, inceleme, mülakat planlama ve sonucu, kabul ve kontenjan elle denendi. Öğrenciye giden bildirimler, kariyer merkezi ve rol/yetki değiştirme canlıda denenmedi | Telefonda elle denemek |

## 5. Gereksinim – Test Eşlemesi

**Ö:** öncelik (Y yüksek, O orta, D düşük). `…/` = `test/features/`. "AT" ve "EK" numaraları güvenlik kuralı testleridir.

| FR | Ö | Test – dosya | Sonuç |
|---|---|---|---|
| FR-AUTH-01 | Y | T-AUTH-01 – `…/auth/data/auth_repository_impl_test.dart`<br>Senaryo B1 – `integration_test/app_flow_test.dart`<br>EK-01 – `test/rules/rules.test.js` | Geçti |
| FR-AUTH-02 | Y | T-AUTH-05 – `test/core/utils/validators_test.dart` | Geçti |
| FR-AUTH-03 | Y | "doğru bilgilerle ana sayfa açılır", "şirket hesabı giriş yapınca" – `…/auth/presentation/auth_screens_test.dart`<br>Senaryo B1 – `integration_test/app_flow_test.dart` | Geçti |
| FR-AUTH-04 | Y | "şifre sıfırlama: gönderince sonuç görünür" – `…/auth/presentation/auth_screens_test.dart` | Geçti – gerçek e-postanın gelmesi elle denenecek |
| FR-AUTH-05 | Y | "oturum yok → null, giriş → kullanıcı, çıkış → null" – `…/auth/data/auth_repository_impl_test.dart` | Geçti – kapatıp açınca oturumun sürdüğü 2 Ocak 2027'de telefonda görüldü |
| FR-AUTH-06 | Y | "ayarlardan çıkış yapınca" – `…/auth/presentation/auth_screens_test.dart`<br>T-AUTH-06 – `test/core/router/route_guard_test.dart` | Geçti |
| FR-AUTH-07 | Y | T-AUTH-06, "ilan ve şirket sayfalarını görebilir" – `test/core/router/route_guard_test.dart`<br>EK-20 – `test/rules/rules.test.js` | Geçti |
| FR-AUTH-08 | O | T-AUTH-03, "hesap pasifleştirilince otomatik çıkış yapılır" – `…/auth/data/auth_repository_impl_test.dart`<br>AT-20 – `test/rules/rules.test.js`<br>Senaryo D – `integration_test/app_flow_test.dart` | Geçti |
| FR-CV-01 | Y | "kişisel bilgiler ve eğitim girilince %50" – `…/student_cv/presentation/cv_screens_test.dart`<br>Senaryo A – `integration_test/app_flow_test.dart` | Geçti |
| FR-CV-02 | Y | "eğitim onayla silinir", "kişisel bilgiler ve eğitim girilince %50" – `…/student_cv/presentation/cv_screens_test.dart`<br>EK-23 – `test/rules/rules.test.js` | Geçti |
| FR-CV-03 | Y | "her bölüm kendi koleksiyonuna yazılır" – `…/student_cv/data/cv_repository_impl_test.dart` | Geçti |
| FR-CV-04 | Y | "yetenek düzenlenirken yalnızca seviye değişir" – `…/student_cv/presentation/cv_screens_test.dart`<br>"aynı yetenek ikinci kez eklenemez" – `…/student_cv/domain/cv_use_cases_test.dart` | Geçti |
| FR-CV-05 | O | "her bölüm kendi koleksiyonuna yazılır" – `…/student_cv/data/cv_repository_impl_test.dart` | Geçti |
| FR-CV-06 | O | "her bölüm kendi koleksiyonuna yazılır" – `…/student_cv/data/cv_repository_impl_test.dart`<br>"kayıt başarısızsa form ve yazılanlar kalır" – `…/student_cv/presentation/cv_screens_test.dart` | Geçti |
| FR-CV-07 | O | T-CV-01 – `…/student_cv/domain/cv_completion_calculator_test.dart`<br>T-CV-06 – `…/student_cv/presentation/cv_screens_test.dart` | Geçti |
| FR-CV-08 | Y | T-APP-02 – `…/application/domain/application_rules_test.dart`<br>AT-08 – `test/rules/rules.test.js` | Geçti |
| FR-CV-09 | Y | "şirketin gördüğü CV" – `…/student_cv/presentation/cv_screens_test.dart`<br>AT-11, EK-05 – `test/rules/rules.test.js`<br>Senaryo B2 – `integration_test/app_flow_test.dart` | Geçti |
| FR-COMP-01 | Y | "ilk kayıt: eksik form gönderilmez" – `…/company/presentation/company_screens_test.dart`<br>T-COMP-01 – `…/company/data/company_repository_impl_test.dart`<br>Senaryo B1 – `integration_test/app_flow_test.dart` | Geçti |
| FR-COMP-02 | Y | "yeni şirket onay bekler durumda oluşur" – `…/company/domain/company_use_cases_test.dart`<br>EK-18 – `test/rules/rules.test.js` | Geçti |
| FR-COMP-03 | Y | "reddedilen şirket gerekçeyi görür" – `…/company/presentation/company_screens_test.dart`<br>EK-25 – `test/rules/rules.test.js` | Geçti |
| FR-COMP-04 | Y | T-COMP-06 – `…/company/presentation/company_screens_test.dart`<br>T-DASH-02 – `…/dashboard/home_screen_test.dart`<br>AT-05 – `test/rules/rules.test.js`<br>Senaryo B1 – `integration_test/app_flow_test.dart` | Geçti |
| FR-COMP-05 | O | "misafir görür; vergi no ve adres gizli" – `…/company/presentation/company_screens_test.dart`<br>EK-28 – `test/rules/rules.test.js` | Geçti |
| FR-POST-01 | Y | "eksik form gönderilmez; dolu form yayınlanır" – `…/posting/presentation/posting_screens_test.dart`<br>AT-06 – `test/rules/rules.test.js`<br>Senaryo B1 – `integration_test/app_flow_test.dart` | Geçti |
| FR-POST-02 | Y | "yayındaki ilan düzenlenir" – `…/posting/presentation/posting_screens_test.dart`<br>T-POST-03 – `…/posting/domain/posting_rules_test.dart` | Geçti |
| FR-POST-03 | Y | "silme onay ister" – `…/posting/presentation/posting_screens_test.dart`<br>T-POST-04 – `…/posting/domain/posting_rules_test.dart`<br>EK-26 – `test/rules/rules.test.js` | Geçti |
| FR-POST-04 | Y | "taslak yayına alınır, kapatılır" – `…/posting/presentation/posting_screens_test.dart`<br>EK-26 – `test/rules/rules.test.js` | Geçti |
| FR-POST-05 | Y | T-POST-01 – `…/posting/domain/posting_rules_test.dart`<br>T-APP-05 – `…/application/data/application_repository_impl_test.dart`<br>AT-09, EK-32 – `test/rules/rules.test.js` | Geçti |
| FR-POST-06 | Y | "misafir: kontenjan, son tarih ve giriş butonu" – `…/posting/presentation/posting_screens_test.dart`<br>Senaryo B2 – `integration_test/app_flow_test.dart` | Geçti |
| FR-POST-07 | O | "kariyer merkezi onaylayınca ilan kalkar" – `…/posting/presentation/posting_screens_test.dart`<br>EK-07 – `test/rules/rules.test.js` | Geçti |
| FR-SRCH-01 | Y | T-POST-06 – `…/posting/presentation/posting_screens_test.dart`<br>AT-03 – `test/rules/rules.test.js`<br>Senaryo A – `integration_test/app_flow_test.dart` | Geçti |
| FR-SRCH-02 | Y | T-POST-06 – `…/posting/presentation/posting_screens_test.dart`<br>T-POST-02 – `…/posting/domain/posting_rules_test.dart` | Geçti |
| FR-SRCH-03 | Y | "filtre uygulanır ve etiketten kaldırılır" – `…/posting/presentation/posting_screens_test.dart`<br>EK-28 – `test/rules/rules.test.js` | Geçti |
| FR-SRCH-04 | O | "25 ilanda kaydırınca ikinci sayfa yüklenir" – `…/posting/presentation/posting_screens_test.dart` | Geçti |
| FR-APP-01 | Y | "ön yazıyla başvurulur" – `…/application/presentation/application_screens_test.dart`<br>Senaryo A – `integration_test/app_flow_test.dart` | Geçti |
| FR-APP-02 | Y | T-APP-03 – `…/application/domain/application_rules_test.dart`<br>AT-07 – `test/rules/rules.test.js` | Geçti |
| FR-APP-03 | Y | "sekmeler devam eden ve sonuçlananları ayırır" – `…/application/presentation/application_screens_test.dart`<br>EK-10 – `test/rules/rules.test.js`<br>Senaryo A – `integration_test/app_flow_test.dart` | Geçti |
| FR-APP-04 | Y | T-APP-06 – `…/application/domain/application_rules_test.dart`<br>"S12: geçmiş görünür" – `…/application/presentation/application_screens_test.dart`<br>AT-15 – `test/rules/rules.test.js` | Geçti |
| FR-APP-05 | Y | "duruma ve ilana göre filtrelenir" – `…/application/presentation/application_screens_test.dart`<br>EK-31 – `test/rules/rules.test.js` | Geçti |
| FR-APP-06 | Y | T-APP-01 – `…/application/domain/application_rules_test.dart`<br>T-APP-08 – `…/application/presentation/application_screens_test.dart`<br>AT-13, EK-04 – `test/rules/rules.test.js`<br>Senaryo B2 – `integration_test/app_flow_test.dart` | Geçti |
| FR-APP-07 | Y | T-APP-04 – `…/application/data/application_repository_impl_test.dart`<br>AT-12 – `test/rules/rules.test.js`<br>Senaryo B2 – `integration_test/app_flow_test.dart` | Geçti |
| FR-APP-08 | Y | "red: gerekçe geçmişe yazılır" – `…/application/data/application_repository_impl_test.dart`<br>EK-15 – `test/rules/rules.test.js` | Geçti |
| FR-APP-09 | O | "S12: geçmiş görünür" – `…/application/presentation/application_screens_test.dart` | Geçti |
| FR-INT-01 | Y | "S19 → "Mülakata çağır"" – `…/interview/presentation/interview_screens_test.dart`<br>EK-06 – `test/rules/rules.test.js` | Geçti |
| FR-INT-02 | O | "S20: düzenlenir, onayla iptal edilir" – `…/interview/presentation/interview_screens_test.dart`<br>EK-36 – `test/rules/rules.test.js` | Geçti |
| FR-INT-03 | Y | "yaklaşan ve geçmiş ayrılır" – `…/interview/presentation/interview_screens_test.dart`<br>EK-38 – `test/rules/rules.test.js` | Geçti |
| FR-INT-04 | D | "S20: saati geçince sonuç girilir" – `…/interview/presentation/interview_screens_test.dart`<br>EK-37 – `test/rules/rules.test.js` | Geçti |
| FR-SAVE-01 | O | "öğrenci ilanı kaydeder ve kaldırır" – `…/posting/presentation/posting_screens_test.dart`<br>T-POST-07 – `…/posting/domain/posting_rules_test.dart`<br>EK-29 – `test/rules/rules.test.js` | Geçti |
| FR-SAVE-02 | O | "kaydırınca kalkar, "Geri al" geri getirir" – `…/posting/presentation/posting_screens_test.dart` | Geçti |
| FR-NOT-01 | Y | T-NOT-01 – `…/notification/domain/notification_factory_test.dart`<br>"red: gerekçe geçmişe yazılır" – `…/application/data/application_repository_impl_test.dart` | Geçti |
| FR-NOT-02 | O | "yeni başvuru → şirket sahibine" – `…/notification/domain/notification_factory_test.dart`<br>"beş yazma aynı anda yapılır" – `…/application/data/application_repository_impl_test.dart` | Geçti |
| FR-NOT-03 | O | "şirket reddi gerekçeyi içerir" – `…/notification/domain/notification_factory_test.dart`<br>EK-24 – `test/rules/rules.test.js` | Geçti |
| FR-NOT-04 | O | "mülakat daveti şirket adı" – `…/notification/domain/notification_factory_test.dart`<br>"planlama: mülakat ve öğrenciye bildirim" – `…/interview/data/interview_repository_impl_test.dart` | Geçti |
| FR-NOT-05 | Y | "dokununca okundu olur", T-NOT-02, "kaydırınca silinir" – `…/notification/presentation/notification_screen_test.dart`<br>EK-40 – `test/rules/rules.test.js` | Geçti |
| FR-NOT-06 | O | "yeni bildirim gelince rozet anında artar" – `…/notification/presentation/notification_screen_test.dart` | Geçti |
| FR-CAR-01 | Y | "onaylanan şirket "Onaylanan" sekmesine geçer" – `…/company/presentation/company_screens_test.dart`<br>Senaryo B1 – `integration_test/app_flow_test.dart` | Geçti |
| FR-CAR-02 | Y | T-COMP-04 – `…/company/data/company_repository_impl_test.dart`<br>"red için gerekçe zorunlu" – `…/company/presentation/company_screens_test.dart`<br>AT-17 – `test/rules/rules.test.js`<br>Senaryo B1 – `integration_test/app_flow_test.dart` | Geçti |
| FR-CAR-03 | O | "başvuruları görür, süzer, inceler ama değiştiremez" – `…/application/presentation/application_screens_test.dart`<br>EK-46 – `test/rules/rules.test.js` | Geçti – ilan listesinde yayındakiler, başvurusu olan kapalı ilanlar başvuru detayından görünür |
| FR-ADM-01 | Y | "e-posta araması ve rol filtresi" – `…/user_management/presentation/user_management_screens_test.dart`<br>EK-43 – `test/rules/rules.test.js`<br>Senaryo C – `integration_test/app_flow_test.dart` | Geçti |
| FR-ADM-02 | Y | "rol onayla değişir" – `…/user_management/presentation/user_management_screens_test.dart`<br>T-USR-03 – `…/user_management/data/user_management_repositories_test.dart`<br>Senaryo C, Senaryo D – `integration_test/app_flow_test.dart` | Geçti |
| FR-ADM-03 | Y | "hesap pasifleştirilir; hata olursa" – `…/user_management/presentation/user_management_screens_test.dart`<br>"pasifleştirme ve aktifleştirme" – `…/user_management/data/user_management_repositories_test.dart`<br>Senaryo D – `integration_test/app_flow_test.dart` | Geçti |
| FR-ADM-04 | O | "öğrencinin kaydetme yetkisi kaldırılır" – `…/role_management/role_management_screen_test.dart`<br>T-ROLE-03 – `…/role_management/role_repository_impl_test.dart`<br>Senaryo D – `integration_test/app_flow_test.dart` | Geçti |
| FR-ADM-05 | O | "yeni sektör eklenince listede görünür", "dört sekme de başlangıç verisini gösterir" – `…/system_data/presentation/system_data_screens_test.dart`<br>EK-19 – `test/rules/rules.test.js` | Geçti |
| FR-ADM-06 | O | T-USR-03 – `…/user_management/data/user_management_repositories_test.dart`<br>T-COMP-04 – `…/company/data/company_repository_impl_test.dart`<br>EK-24 – `test/rules/rules.test.js` | Geçti |
| FR-ADM-07 | D | "işlem, hedef, yapan ve tarih görünür" – `…/user_management/presentation/user_management_screens_test.dart`<br>EK-44 – `test/rules/rules.test.js` | Geçti |
| FR-REP-01 | Y | "admin ve kariyer merkezi sistem geneli raporu görür" – `…/report/reports_screen_test.dart`<br>EK-42 – `test/rules/rules.test.js` | Geçti |
| FR-REP-02 | O | "admin ve kariyer merkezi sistem geneli raporu görür" – `…/report/reports_screen_test.dart` | Geçti |
| FR-REP-03 | O | "şirket yalnızca kendi ilan ve başvurularını görür" – `…/report/reports_screen_test.dart` | Geçti |
| FR-REP-04 | O | T-REP-02 – `…/report/reports_screen_test.dart` | Geçti |
| FR-SET-01 | D | "tema seçilince" – `…/auth/presentation/auth_screens_test.dart` | Geçti |
| FR-SET-02 | O | "şifre değiştirme: boş form" – `…/auth/presentation/auth_screens_test.dart`<br>T-AUTH-09 – `…/auth/data/auth_repository_impl_test.dart` | Geçti |
| FR-SET-03 | D | T-AUTH-11 – `…/auth/presentation/auth_screens_test.dart`<br>T-AUTH-10 – `…/auth/data/auth_repository_impl_test.dart`<br>EK-21 – `test/rules/rules.test.js` | Geçti |

# Bugüne Kadar Yaptıklarımız

Bu dosya projede **gerçekten yapılmış** işleri gün gün anlatır. Planlanan işler burada yer almaz; onlar
[prompts/](../prompts/README.md) ve [modules/](modules/README.md) klasörlerindedir. Tarihler git geçmişinden ve
prompt dosyalarındaki çalıştırma kayıtlarından alınmıştır.

**Son güncelleme:** 2 Ocak 2027

## Kısa özet

| Adım | Ne yaptık | Durum |
|---|---|---|
| [00](../prompts/setup/project-setup.md) | Flutter projesini kurduk | Bitti |
| [01](../prompts/setup/pdd-documentation.md) | Dokümanları yazdık | Bitti |
| [02](../prompts/setup/firebase-setup.md) | Firebase'i kurup uygulamaya bağladık | Bitti |
| [03](../prompts/setup/core-infrastructure.md) | Ortak altyapıyı kodladık | Bitti |
| [04](../prompts/setup/database-seed.md) | Başlangıç verilerini ve yükleme script'ini hazırladık | Bitti (31 Aralık'ta gerçek veritabanına yüklendi) |
| [05](../prompts/security/authorization.md) | Güvenlik kurallarını yazdık, test ettik, yükledik | Bitti |
| [06](../prompts/security/authentication.md) | Giriş, kayıt, şifre sıfırlama ve Ayarlar ekranlarını yazdık | Giriş, çıkış ve oturumun açık kalması telefonda denendi; şifre sıfırlama e-postası kaldı |
| [07](../prompts/modules/system-data/base.md) | Sektör, şehir, üniversite ve yetenek seçimlerini ve yönetim ekranını yazdık | Listeler telefonda görüldü; ekleme ve düzenleme denenmedi |
| [08](../prompts/modules/student-cv/base.md) | Öğrencinin dijital CV ekranlarını yazdık | Kişisel bilgiler ve eğitim telefonda denendi; diğer bölümler kaldı |
| [09](../prompts/modules/company/base.md) | Şirket kaydı, onayı ve şirket sayfasını yazdık | Kayıt, onay ve şirket sayfası telefonda denendi; reddetme kaldı |
| [10](../prompts/modules/posting/base.md) | Staj ilanlarını, aramayı ve kayıtlı ilanları yazdık | Yayınlama, arama ve kaydetme telefonda denendi; ilan kapatma kaldı |
| [11](../prompts/modules/application/base.md) | Başvuru yapmayı, takibini ve şirketin kararlarını yazdık | Bitti (başvuru, inceleme ve kabul telefonda canlı denendi) |
| [12](../prompts/modules/interview/base.md) | Mülakat planlamayı, sonucunu ve öğrencinin mülakat listesini yazdık | Planlama ve sonuç telefonda denendi; öğrenci listesi dolu hâliyle kaldı |
| [13](../prompts/modules/notification/base.md) | Bildirimler ekranını ve menüdeki okunmamış rozetini yazdık | Şirkete gelen bildirimler telefonda görüldü; öğrenciye gidenler kaldı |
| [14](../prompts/modules/dashboard/base.md) | Dört rolün ana sayfasını yazdık | Admin, şirket ve öğrenci telefonda görüldü; kariyer merkezi kaldı |
| [15](../prompts/modules/reporting/base.md) | Rapor ekranını ve grafikleri yazdık | Admin raporu telefonda görüldü; öğrenci ve şirket raporu kaldı |
| [16](../prompts/modules/user-management/base.md) | Kullanıcı yönetimi ve işlem kayıtları ekranlarını yazdık | Ekranlar telefonda görüldü; rol değiştirme ve pasifleştirme denenmedi |
| [17](../prompts/modules/role-management/base.md) | Rol ve yetki yönetimi ekranını yazdık | Ekran telefonda görüldü; yetki değiştirme denenmedi |
| [18](../prompts/quality/testing.md) | Uçtan uca testleri ve [test raporunu](07-test-report.md) yazdık | Uçtan uca testleri telefonda çalıştırmak kaldı |

Bütün ekranlar yazıldı, geçici boş sayfa kalmadı.

---

## 6 Aralık – Projeyi kurduk (Prompt 00)

**Ne yaptık:** Flutter projesini oluşturduk, paketleri ekledik ve SOLID'e uygun klasör yapısını kurduk.

**Nerede:**
- `pubspec.yaml`: kullandığımız paketler (Firebase, Riverpod, go_router, get_it ve diğerleri)
- `lib/core/`: bütün modüllerin ortak kullandığı kodlar
- `lib/features/`: her modülün kendi klasörü
- `lib/core/errors/failure.dart`, `lib/core/utils/result.dart`: hataların uygulamada tek biçimde taşınması
- `docs/03-technical-architecture.md`: mimari kararlar

## 7 Aralık – Ana dokümanları yazdık (Prompt 01)

**Ne yaptık:** Kod yazmadan önce projenin ne yapacağını belirledik.

**Nerede:**
- `docs/01-project-overview.md`: projenin amacı, roller ve kapsam
- `docs/02-functional-requirements.md`: numaralı gereksinimler
- `docs/04-database-design.md`: 23 koleksiyon, alanları ve ilişkileri
- `docs/05-ui-ux-guidelines.md`: 28 ekranın tasarımı (sonradan 30 oldu)
- `docs/06-authentication-authorization.md`: kim neyi yapabilir

**Aldığımız kararlar:** CV'yi PDF olarak değil form olarak tutmak ve Cloud Functions kullanmamak.
İkisinin de nedeni, bu Firebase özelliklerinin ücretli plan gerektirmesi.

## 8 Aralık – Modül ve prompt dokümanlarını yazdık (Prompt 01)

**Ne yaptık:** Projeyi 12 modüle ayırdık ve geliştirme sırasını 00'dan 18'e kadar prompt'lara böldük.

**Nerede:** `docs/modules/` (12 modül dokümanı) ve 19 prompt (o gün `docs/prompts/`, 31 Aralık'tan beri `prompts/`)

## 9 Aralık – Ortak altyapıyı kodladık (Prompt 03, birinci bölüm)

**Ne yaptık:** Önce prompt metinlerini düzenledik, sonra bütün ekranların kullanacağı ortak kodları yazdık.
02'yi (Firebase) sonraya bıraktığımız için 03'e ondan önce başladık.

**Nerede:**
- `lib/core/constants/`: roller, yetkiler, koleksiyon adları
- `lib/core/router/`: 30 sayfa adresi ve rolü uymayan kullanıcıyı yönlendiren `route_guard.dart`
- `lib/core/services/permission_service.dart`: hangi rolün hangi işlemi yapabildiği
- `lib/core/widgets/`: buton, metin kutusu, yükleniyor, hata ve boş ekran gibi 11 ortak bileşen
- `lib/core/errors/firebase_error_mapper.dart`: Firebase hatalarını Türkçe mesaja çevirme

## 16 Aralık – Altyapıyı tamamladık (Prompt 03, ikinci bölüm)

**Ne yaptık:** Bildirim ve işlem kaydı (audit log) modüllerinin temel sınıflarını ve altyapının testlerini yazdık.
Bu iki modülün yalnızca `domain` katmanı var; veritabanı kodu ve ekranları henüz yok.

**Nerede:**
- `lib/features/notification/domain/`: bildirim sınıfları
- `lib/features/user_management/domain/`: işlem kaydı sınıfları
- `test/`: 50 test, hepsi geçti
- `README.md`: projenin tanıtımı
- `tool/seed/seed_data.json`: başlangıç verileri (Prompt 04'ün ilk parçası, commit tarihi 24 Aralık)

## 24 Aralık – Firebase hazırlığına başladık (Prompt 02, birinci bölüm)

**Ne yaptık:** Başlangıç verilerini commit ettik, Firebase komut satırı araçlarını kurduk ve ayar dosyalarını yazdık.

**Nerede:**
- `test/tool/seed_data_test.dart`: başlangıç verilerini kontrol eden 9 test
- `firebase.json`: Firebase ayarları
- `firestore.indexes.json`: dokümandaki 12 sorgu için 15 indeks
- `firestore.rules`: o gün her şeyi kapatan geçici kural
- `android/app/build.gradle.kts`: en düşük Android sürümü 7.0 (API 24)

## 25 Aralık – Güvenlik, Firebase bağlantısı, veri script'i, giriş ekranları ve sabit veriler (Prompt 05, 02, 04, 06 ve 07)

**1. Güvenlik kurallarını yazdık (05).** Kimin neyi okuyup yazabileceği artık sunucuda kontrol ediliyor.
- `firestore.rules`: gerçek kurallar
- `test/rules/rules.test.js`: 40 test, hepsi geçti (20'si dokümandaki senaryolar, 20'si ek)
- `docs/06-authentication-authorization.md` §6.2: ilk taslaktan farklar ve nedenleri

**2. Firebase projesini açtık ve uygulamayı bağladık (02).**
- Ücretsiz Spark planında `internmeet-mobile` projesi, Frankfurt'ta (`europe-west3`) Firestore veritabanı
- E-posta ve şifreyle giriş Firebase'de açıldı
- Kurallar ve indeksler gerçek projeye yüklendi
- `lib/main.dart`: uygulama açılırken önce Firebase başlatılıyor
- `lib/core/widgets/startup_error_app.dart`: Firebase açılamazsa "Tekrar dene" ekranı
- Uygulamayı telefona (Samsung A24) kurup açtık: Firebase hatasız başladı, geçici "İlanlar" sayfası göründü

**3. Başlangıç verilerini yükleyen script'i yazdık (04).**
- `tool/seed/seed_firestore.dart`: roller, yetkiler, 81 il, sektörler, üniversiteler, yetenekler (toplam 207 kayıt)
- Bilgisayardaki emulator'de iki kez çalıştırdık, kayıtlar çoğalmadı
- Gerçek veritabanı **henüz boş**: yüklemek için admin hesabı, onun için de kayıt ekranının (06) gerçek Firebase ile çalışması gerekiyor

**4. Giriş, kayıt ve şifre sıfırlama ekranlarını yazdık (06, Bölüm 1).** Tasarım beyaz–mavi.
- `lib/features/auth/domain/`: ne yapılabileceği (giriş, kayıt, çıkış, şifre sıfırlama), Firebase'den habersiz
- `lib/features/auth/data/`: Firebase ile konuşan kod ve iş kuralları (`auth_repository_impl.dart`)
- `lib/features/auth/presentation/`: ekranlar; ortak mavi-beyaz düzen `auth_layout.dart`
- `lib/core/theme/`: beyaz–mavi tema
- Ayarlar ekranına profil bilgisi ve çıkışı koyduk
- Testler geçti, ama gerçek Firebase ile kayıt ve giriş **henüz denenmedi**

**5. Koddaki açıklama satırlarını Türkçeye çevirdik.** Yalnızca açıklamalar değişti, kod aynı kaldı. Kural ortak
prompt'a da eklendi ([prompts/README.md](../prompts/README.md)).

**6. Ayarlar ekranını tamamladık (06, Bölüm 2).**
- Şifre değiştirme (`change_password_sheet.dart`): önce mevcut şifre doğrulanıyor
- Hesap silme (`delete_account_sheet.dart`): yalnızca öğrenci ve şirket için; şifre ve onay istiyor
- Tema seçimi (açık / koyu / sistem): şimdilik uygulama kapanınca açık temaya dönüyor
- Uygulama sürümü ekranın altında
- `firestore.rules`: hesap silmek için dar bir izin ekledik. Gerçek projeye **henüz yüklenmedi**

**7. Son sürümü telefona (Samsung A24) kurduk.** Uygulama açıldı, giriş ekranı düzgün göründü. Kayıt ve giriş
**henüz denenmedi**.

**8. Sabit veriler modülünü yazdık (07).** Sektör, şehir, üniversite ve yetenek listeleri.
- `lookup_dropdown.dart`, `skill_multi_select.dart`: CV, şirket ve ilan formlarında kullanılacak aramalı seçim alanları
- `system_data_screen.dart`: admin'in listeleri yönettiği ekran; şehirler yalnızca görüntüleniyor
- `save_lookup_item_use_case.dart`: aynı isimde ikinci kaydı engelliyor
- `lib/core/utils/turkish_text.dart`: Türkçe harflere uygun arama ve sıralama
- Gerçek veritabanı hâlâ boş, bu yüzden gerçek veriyle **henüz denenmedi**

**Gün sonu test durumu:** 130 Flutter testi ve 42 güvenlik kuralı testi geçti, `flutter analyze` hatasız.

## 26 Aralık – Öğrenci CV'si, şirket yönetimi, staj ilanları ve başvurular (Prompt 08–11)

**1. Öğrenci CV'si (08).** Öğrencinin CV'sini formlarla doldurduğu ekranları yazdık: kişisel bilgiler, eğitim, deneyim, yetenek,
sertifika ve dil. Ekranın üstünde doluluk yüzdesi ve başvuru için eksik olanlar görünüyor.

Hepsi `lib/features/student_cv/` içinde:
- `cv_completion_calculator.dart`: doluluk yüzdesini ve başvuruya uygunluğu hesaplıyor
- `cv_validators.dart`: telefon, yaş, not ortalaması, tarih ve bağlantı kontrolleri
- `save_cv_item_use_case.dart`: beş bölümün kaydını tek sınıfla yapıyor
- `cv_repository_impl.dart`: altı ayrı Firestore kaynağını tek CV'de birleştiriyor
- `cv_profile_screen.dart`, `cv_section_form_screen.dart`: CV ekranı ve bölüm formları
- `cv_readonly_view.dart`: şirketin göreceği, değiştirilemeyen CV (11'de Aday Detayı ekranına bağlandı)
- `lib/core/localization/turkish_date_picker_localizations.dart`: takvimi Türkçe gösteriyor

**2. Şirket yönetimi (09).** Şirket yetkilisi bilgilerini girip onaya gönderiyor; kariyer merkezi onaylıyor ya da
gerekçesiyle reddediyor; reddedilen şirket düzeltip tekrar gönderebiliyor. Hepsi `lib/features/company/` içinde:
- `company_repository_impl.dart`: şirket kaydını, kararı, bildirimi ve işlem kaydını tek seferde yazıyor
- `company_info.dart`: şirketin değiştirebildiği alanlar; onay durumu burada yok
- `company_profile_screen.dart`: şirketin kendi sayfası ve durum kutusu
- `company_approvals_screen.dart`, `company_review_sheet.dart`: kariyer merkezinin onay ekranı
- `company_public_screen.dart`: herkese açık şirket sayfası

**3. Staj ilanları (10).** Şirket ilan hazırlayıp yayınlıyor, kapatıyor ya da siliyor. Herkes ilanları arayıp filtreleyebiliyor,
öğrenci ilan kaydedebiliyor, kariyer merkezi uygunsuz ilanı kaldırabiliyor. Hepsi `lib/features/posting/` içinde:
- `posting.dart`: ilan başvuruya açık mı, kaç kişilik yer kaldı; bu hesaplar yalnızca burada
- `posting_validators.dart`: başlık, süre, kontenjan ve son başvuru tarihi kontrolleri
- `posting_repository_impl.dart`: ilan listesini 20'şer getiriyor; durumu ve şirketin ilan sayısını birlikte yazıyor
- `posting_list_screen.dart`, `posting_detail_screen.dart`: ilan listesi ve ilan detayı
- `company_postings_screen.dart`, `posting_form_screen.dart`: şirketin ilanları ve ilan formu
- `saved_postings_screen.dart`: öğrencinin kaydettiği ilanlar
- `lib/core/utils/search_keyword_builder.dart`: aramada kullanılan kelimeleri üretiyor

`firestore.rules`'a bir kural ekledik: kariyer merkezinin kaldırdığı ilan yeniden yayınlanamaz. Gerçek projeye
**henüz yüklenmedi**.

**4. Başvurular (11).** Öğrenci ilana ön yazıyla başvuruyor, başvurusunun durumunu izliyor ve geri çekebiliyor. Şirket gelen
başvuruları filtreliyor, adayın CV'sini görüyor; incelemeye alıyor, mülakata çağırıyor, kabul ediyor ya da gerekçeyle
reddediyor. Hepsi `lib/features/application/` içinde:
- `application_status_policy.dart`: hangi durumdan hangisine geçilebilir; butonlar ve kaydetme aynı tabloya bakıyor
- `application.dart`: başvuru ID'sini ilan ve öğrenciden üretiyor; aynı ilana ikinci başvuru bu yüzden mümkün değil
- `application_repository_impl.dart`: başvuru, kabul ve geri çekmeyi "ya hepsi ya hiçbiri" yazıyor; kabulde kontenjanı aynı
  işlemin içinde kontrol ediyor, son kontenjan dolunca ilanı kapatıyor
- `my_applications_screen.dart`, `application_detail_screen.dart`: öğrencinin başvuruları ve durum geçmişi
- `company_applications_screen.dart`, `applicant_detail_screen.dart`: şirketin gelen başvuruları ve aday sayfası
- `lib/core/data/firestore_transaction_runner.dart`: "önce oku, sonra yaz" işlemlerini çalıştırıyor

"Mülakata çağır" o gün yalnızca durumu değiştiriyordu; mülakat ekranı 27 Aralık'ta (12) eklendi.

**Telefonda gördüğümüz:** 10'a kadar olan sürüm telefona kuruldu ve öğrenci hesabıyla giriş yapıldığını gördük; yani giriş gerçek
Firebase ile çalışıyor.

**Kalan:** Dördü de gerçek Firebase ile **henüz denenmedi**. Şehir, sektör ve üniversite listeleri gerçek veritabanında
olmadığı için önce başlangıç verileri yüklenmeli. 11'i içeren sürüm derlendi ama telefon bağlı olmadığı için kurulmadı.

**Gün sonu test durumu:** 296 Flutter testi ve 53 güvenlik kuralı testi geçti, `flutter analyze` hatasız.

## 27 Aralık – Mülakatlar, bildirimler, ana sayfa, raporlar ve yeni arayüz (Prompt 12, 13, 14 ve 15)

**1. Mülakatlar (12).** Şirket "Mülakata çağır" deyince mülakat formu açılıyor; tarih, saat, süre, tür ve link ya da adres giriyor. Planlanmış
mülakatı düzenleyebiliyor, iptal edebiliyor ve saati geçince sonucunu yazabiliyor. Öğrenci mülakatlarını "Yaklaşan" ve
"Geçmiş" olarak görüyor; linke dokununca kopyalanıyor. Hepsi `lib/features/interview/` içinde:
- `interview_validators.dart`: tarih gelecekte mi, süre 15-180 dakika mı, link ya da adres girilmiş mi
- `schedule_interview_use_case.dart`: yalnızca mülakat aşamasındaki başvuruya ve aynı anda tek mülakat planlatıyor
- `record_interview_result_use_case.dart`: sonucu yalnızca mülakat saatinden sonra kabul ediyor
- `interview_repository_impl.dart`: mülakatı ve öğrenciye giden bildirimi birlikte yazıyor
- `interview_form_screen.dart`, `my_interviews_screen.dart`: şirketin formu ve öğrencinin listesi
- `application_interviews.dart`: başvuru detaylarındaki "Mülakat" bölümü
- `lib/core/widgets/app_time_field.dart`: Türkçe, 24 saatlik saat seçici

`firestore.rules`'a aynı kontrolleri ekledik: geçmiş tarihli ya da linksiz mülakat, saati gelmeden sonuç ve iptal edilmiş mülakatı
değiştirmek sunucuda da engelleniyor. Gerçek projeye **henüz yüklenmedi**.

**2. Bildirimler (13).** Önceki adımlarda kaydedilen bildirimleri gösteren ekranı yazdık. Kullanıcı bildirime dokununca bildirim
okundu oluyor ve ilgili sayfa açılıyor; kaydırarak silebiliyor, hepsini birden okundu yapabiliyor. Alt menüde okunmamış
sayısı görünüyor. Hepsi `lib/features/notification/` içinde:
- `notifications_screen.dart`, `notification_tile.dart`: bildirim listesi ve tek bildirimin görünümü
- `notification_route.dart`: bildirime dokununca hangi sayfanın açılacağı
- `notification_repository_impl.dart`: bildirimleri 30'ar okuyor, okundu yapıyor ve siliyor
- `lib/core/widgets/unread_badge.dart`: menüdeki kırmızı sayı

**3. Ana sayfa (14).** Giriş yapan herkes kendi rolüne göre bir ana sayfa görüyor. Öğrenci CV doluluğunu, başvuru özetini, yaklaşan
mülakatını ve son ilanları; şirket onay durumunu, yeni başvuru sayısını ve ilanlarına gelen başvuruları; kariyer merkezi ve
admin genel sayıları görüyor. Aşağı çekince sayfa yenileniyor. Hepsi `lib/features/dashboard/` içinde:
- `home_screen.dart`: role göre doğru sayfayı seçiyor
- `student_home_view.dart`, `company_home_view.dart`, `career_center_home_view.dart`, `admin_home_view.dart`: dört ana sayfa
- `lib/core/widgets/stat_card.dart`: sayı kartı; biri yüklenemezse diğerleri çalışmaya devam ediyor
- `lib/features/report/`: sayıları sunucuda saydıran sınıflar; raporlar ekranı (15) da bunları kullanıyor

**4. Raporlar (15).** Her rol kendi raporunu görüyor. Kariyer merkezi ve admin sistem geneli sayıları, kabul oranını, ilanların
sektörlere dağılımını ve en çok başvuru alan 5 ilanı; şirket ilan başına başvuruyu ve başvurularının durumlarını; öğrenci
kendi başvurularının özetini görüyor. Öğrenci ve şirket rapora ana sayfadaki "Raporlarım" satırından giriyor. Grafikler için
`fl_chart` paketini ekledik. Hepsi `lib/features/report/` içinde:
- `reports_screen.dart`: role göre doğru raporu seçiyor
- `system_report_view.dart`, `company_report_view.dart`, `student_report_view.dart`: üç rapor
- `pie_chart_card.dart`, `bar_chart_card.dart`: halka ve çubuk grafik
- `acceptance_rate.dart`: kabul oranı; sonuçlanan başvuru yoksa "–"
- `chart_items.dart`: grafik verisini sıralıyor, küçük dilimleri "Diğer"de topluyor
- `lib/core/theme/chart_colors.dart`: açık ve koyu tema için grafik renkleri

**5. Arayüzü yeniledik.** Bütün ekranları aynı mavi–beyaz tasarıma geçirdik. Yeni bir özellik eklemedik, yalnızca görünüm
değişti; öğrencinin ana sayfasına ilan listesini açan bir "Staj ilanı ara" kısayolu koyduk.
- `lib/core/theme/app_theme.dart`: renkler, yazı tipi, buton, form alanı ve pencere görünümü tek yerden
- `assets/fonts/`: Plus Jakarta Sans yazı tipi (ücretsiz, lisansı aynı klasörde)
- `lib/core/widgets/` içine ortak parçalar: `app_card.dart` (kart), `icon_badge.dart` (simge kutusu), `initials_avatar.dart`
  (baş harfler), `app_tab_bar.dart` (sekme çubuğu), `icon_halo.dart` (boş ve hata görünümündeki simge)
- Uygulamanın telefondaki adı "InternMeet" oldu; Flutter'ın hazır simgesi yerine mavi zeminde beyaz kep simgesi geldi

**Kalan:** İlk dördü gerçek Firebase ile **henüz denenmedi**. Son sürüm (yeni arayüz dahil) telefona kuruldu.
Uygulama kapalıyken telefona bildirim gelmez; bu, dokümanda kapsam dışıdır.

**Test durumu:** Yeni arayüzle 367 Flutter testi geçti, kod analizi hatasız. 62 güvenlik kuralı testi arayüzden önce
geçmişti; kurallar o zamandan beri değişmedi.

---

## 28 Aralık – Kullanıcı ve rol yönetimi, şirket girişi, son testler (Prompt 16, 17 ve 18)

**1. Kullanıcı yönetimi.** Admin kullanıcıları listeliyor, e-postanın başına göre arıyor, role göre süzüyor. Kullanıcıya
dokununca rolünü değiştirebiliyor, hesabını pasifleştirip yeniden açabiliyor. Kendi hesabını değiştiremiyor; sistemde en az
bir aktif admin kalıyor. Hepsi `lib/features/user_management/` içinde:
- `user_management_screen.dart`, `user_tile.dart`, `user_action_sheet.dart`: liste, kart ve alttan açılan işlem penceresi
- `change_user_role_use_case.dart`, `set_user_active_use_case.dart`: rol değiştirme ve pasifleştirme
- `user_change_guard.dart`: "kendini değiştiremez" ve "son admin kalmalı" kontrolleri
- `user_admin_repository_impl.dart`: değişikliği ve işlem kaydını aynı anda yazıyor

**2. İşlem kayıtları.** Rol değişikliği, pasifleştirme, şirket onayı ve ilan kaldırma gibi işlemleri kimin ne zaman yaptığını
admin görüyor, türüne göre süzüyor. Kayıtlar değiştirilemiyor ve silinemiyor. Admin'in ana sayfasından açılıyor.
- `audit_logs_screen.dart`, `audit_log_tile.dart`

**3. Tekrar eden kodu ortaklaştırdık.** İlan ve kullanıcı listesi aynı sayfalama kodunu kullanıyor:
`lib/core/utils/paged_list_notifier.dart` ve `lib/core/widgets/paged_list_view.dart`.

**4. Güncel kuralları ve indeksleri canlı projeye yükledik.** `firestore.rules` ve `firestore.indexes.json` artık
`internmeet-mobile` projesinde. Başlangıç verileri (şehir, sektör, rol) henüz yüklenmedi.

**5. Rol ve yetki yönetimi (17).** Admin her rolün yetkilerini tabloda görüyor, kutuya dokunup açıp kapatıyor. Yetki
kalkınca ilgili sayfa, sekme ya da buton o roldeki kullanıcılarda kayboluyor. Hepsi `lib/features/role_management/` içinde:
- `role_management_screen.dart`, `permission_matrix_table.dart`: ekran ve yetki tablosu
- `update_role_permission_use_case.dart`: yetkiyi değiştiriyor; admin'in kendini kilitlemesini engelliyor
- `role_permissions_provider.dart`: giriş yapanın yetkilerini canlı okuyor, okunamazsa varsayılanları kullanıyor

**6. Şirket girişi ve arayüz.** Giriş ekranında Öğrenci / Şirket seçimi var; "Şirketini kaydet" kayıt ekranını şirket seçili
açıyor. Panel yine hesabın rolüne göre açılıyor. Giriş, açılış, ana sayfa, Ayarlar ve Sabit Veriler ekranlarını düzenledik.
- `app_segmented_control.dart`, `header_backdrop.dart` (`lib/core/widgets/`)

**7. Uçtan uca testler (18).** Şirket kaydı ve girişi → onay → ilan → öğrenci başvurusu → kabul akışını ve rol değişimini gerçek
ekranlarla denedik (`integration_test/`). Bir hata bulup düzelttik: CV'si boş öğrenci yanlışlıkla "internet yok" mesajı
görüyordu (`lib/core/data/optional_document_stream.dart`). Sonuçlar: [07-test-report.md](07-test-report.md).

**8. Demo veri hazırladık.** Yükleme script'ine `--demo` seçeneği ekledik: demo şirket hesabını, onaylı şirketi ve 5 ilanı
oluşturuyor (`tool/seed/demo_company.dart`, `demo_data.json`). Emulator'de denendi, canlı projeye henüz yüklenmedi.

**9. Kasmayı ve kaydet butonunu düzelttik.** Telefonda kasma ve uzun formlarda butonun altta kalması fark edildi.
- `provider_cache.dart` (`lib/core/utils/`): ana sekmelerin verisi oturum boyunca hazır duruyor, sekme değişince yeniden
  beklenmiyor; oturum değişince siliniyor
- `form_page_layout.dart`: kaydet butonu altta sabit, klavye açıkken de görünüyor; hatada ilk hatalı alana kaydırılıyor
- Alt menüsü olmayan sayfalarda son satır telefonun gezinme çubuğunun altında kalmıyor
- Telefona debug yerine release sürümü kuruldu ve açıldı: APK 170 MB'tan 21 MB'a düştü

**Kalan:** Son sürüm telefona kuruldu ve açıldı; akışlar canlı Firebase projesinde **henüz denenmedi**. Uçtan uca testler bilgisayarda, Chrome'da ve Firebase
emulator'ünde çalıştırıldı.

**Test durumu:** 421 Flutter testi, 65 güvenlik kuralı testi ve 5 uçtan uca senaryo geçti, kod analizi hatasız.

---

## 29 Aralık – Son eksiklerin tamamlanması

**1. Kariyer merkezi artık bütün başvuruları görüyor (FR-CAR-03).** Test raporundaki tek eksik gereksinimdi. Kariyer merkezi ve
admin başvuruları listeliyor, duruma göre süzüyor, öğrencinin CV'sini ve durum geçmişini inceliyor; hiçbir şeyi değiştiremiyor.
Ana sayfadaki "Tüm başvurular" kartından açılıyor. Hepsi `lib/features/application/` içinde:
- `all_applications_screen.dart`: liste
- `applicant_detail_screen.dart`: şirketin aday sayfası, `.readOnly` ile butonsuz açılıyor
- `application_filter_list.dart`: şirketin ve kariyer merkezinin listesi aynı kodu kullanıyor

**2. Eski kalmış dokümanları düzelttik.** Ana `README.md`, modül durum tablosu ve başarı kriterleri artık projenin son halini
anlatıyor.

**Kalan:** Canlı projeye başlangıç ve demo verisini yüklemek (admin hesabı gerekiyor), sonra akışları telefonda denemek.

**Test durumu:** 426 Flutter testi ve 66 güvenlik kuralı testi geçti, kod analizi hatasız.

---

## 31 Aralık – Canlı veritabanına ilk verilerin yüklenmesi

**1. İlk admin hesabı hazır.** Firebase Console'dan hesabın rolünü `admin` yaptık; telefonda yönetici ekranları açıldı.

**2. Başlangıç ve demo verisi canlıda.** `tool/seed/seed_firestore.dart --demo` çalıştırıldı: 33 yetki, 4 rol, 81 şehir, 15 sektör,
32 üniversite, 42 yetenek, onaylı demo şirket ve yayında 5 ilan. Şehir, sektör, üniversite, yetenek ve ilan sayılarını canlıdan
okuyarak doğruladık. İlan listesinin şehir, sektör ve çalışma şekli filtreleri canlı veritabanında sonuç veriyor.

**3. Son sürümü telefona kurduk.** Uygulama açıldı, çökme yok. Uçtan uca testlerin 5'i de bu sürümde yeniden geçti (Chrome ve
emulator'de).

**4. Prompt'ları klasörlere böldük.** Hoca prompt'ların tek dosyada değil, konusuna göre klasörlerde tutulmasını istedi.
`docs/prompts/` altındaki 19 dosya proje kökündeki `prompts/` klasörüne taşındı ve bölündü. Uygulama kodu değişmedi.
- `prompts/rules/`: her prompt'un başındaki ortak kurallar
- `prompts/security/`: kimlik doğrulama ve yetkilendirme
- `prompts/modules/<modül>/`: `base.md` (veri ve iş kuralları) ve `authz.md` (kim ne yapabilir)
- `prompts/screens/`: ekran prompt'ları ve ortak tasarım dili
- `prompts/setup/`, `prompts/quality/`: kurulum, testler ve performans

**5. Dört modül dokümanındaki eksiği tamamladık.** Ana sayfa, raporlar, rol yönetimi ve sabit veriler dokümanlarında hata
yönetimi bölümü yoktu; koddaki davranışa göre eklendi.

**6. Prompt metinlerini sadeleştirdik.** `prompts/` altındaki istekler teknik terimler yerine gündelik dille yeniden yazıldı.
Teknik ayrıntılar `docs/` içinde duruyor. Kod ilk metinlerle üretilmişti ve değişmedi; ilk metinler git geçmişinde.

**Kalan:** Başvuru, mülakat ve bildirim akışını telefonda canlı verilerle denemek.

## 2 Ocak – Telefonda canlı deneme

**1. Uygulamayı telefonda gerçek Firebase ile denedik.** Çökme olmadı.
- Admin: kullanıcılar, şirket onayları, raporlar, sabit veriler, tüm başvurular, roller ve işlem kayıtları açıldı.
- Misafir: ilan listesi, arama ve ilan detayı çalıştı.
- Şirket: boş ilan formu yayınlanmadı, dolu form yayınlandı ("Mobil Uygulama Stajyeri").
- Öğrenci: ilan kaydetme çalıştı. CV eksikken başvuru yapılamadı, eğitim eklenince buton açıldı. İlana başvuru yapıldı ve
  "Beklemede" göründü.
- Şirket: yeni başvuru bildirimi geldi ve adayın sayfasını açtı, CV göründü. Başvuru incelemeye alındı, mülakata çağrıldı ve
  kabul edildi; ilanın kontenjanı 0/2'den 1/2'ye çıktı. Mülakat saati gelince sonucu "Olumlu" olarak kaydedildi.
- Uygulama kapatılıp açılınca oturum açık kaldı.

**2. Bir hata bulup düzelttik.** Adminin "Roller ve yetkiler" ve "İşlem kayıtları" sayfalarında geri tuşu uygulamadan
çıkarıyordu. Artık ana sayfaya dönüyor.
- `lib/features/dashboard/presentation/widgets/admin_home_view.dart`
- `test/features/dashboard/home_screen_test.dart`: 3 yeni test

**Test durumu:** 429 Flutter testi ve 66 güvenlik kuralı testi geçti, kod analizi hatasız.

**3. Kodun tamamını son kez kontrol ettik.** Kullanılmayan dosya yok, `domain` katmanında Flutter ya da Firebase yok, ekranlar
veritabanı koduna doğrudan ulaşmıyor.

**Kalan:** Öğrenciye giden mülakat ve kabul bildirimleri, kariyer merkezi hesabı, rol ve yetki değiştirme, şifre sıfırlama
e-postası telefonda denenmedi.

---

> **Bu dosya nasıl güncellenir:** Bir adım bitince o günün başlığı altına ne yapıldığı ve hangi dosyada olduğu
> eklenir. Yapılmamış ya da denenmemiş bir iş "yapıldı" diye yazılmaz.

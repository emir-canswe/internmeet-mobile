# Prompt 11 – Başvurular Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/application.md](../../screens/application.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/application.md](../../../docs/modules/application.md)

## Amaç
Başvuru yapma, geri çekme, şirketin durum yönetimi, durum geçmişi ve **kontenjan koruması**.
Projenin en kritik iş mantığı.

## Bağlam
- `docs/modules/application.md` (tamamı)
- `docs/04-database-design.md` §3.13–3.14, §5 (DB-01..DB-05)
- `docs/06-authentication-authorization.md` §3.1
- `docs/05-ui-ux-guidelines.md` §7 (S11, S12, S18, S19)
- `features/student_cv` (CvReadonlyView, isCvComplete), `features/posting/domain`, `features/notification/domain`

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [application.md](../../../docs/modules/application.md) §1–2 |
| Veri modeli ve koleksiyonlar | `applications`, `status_history` – `04` §3.13–3.14 |
| Sınıflar, use case'ler | [application.md](../../../docs/modules/application.md) §4 |
| İş kuralları ve backend işlemleri | [application.md](../../../docs/modules/application.md) §6 |
| Ekranlar | [screens/application.md](../../screens/application.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [application.md](../../../docs/modules/application.md) §8 |
| Diğer modüllerle ilişkiler | [application.md](../../../docs/modules/application.md) §9 |
| Test senaryoları | [application.md](../../../docs/modules/application.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi başvuru kısmını yapalım. Projenin en önemli yeri burası, dikkatli ol yanlış olmasın.

Öğrenci ilana başvursun, başvuru "Beklemede" diye başlasın. Başvurmadan önce şunlara bak: CV'si tam mı,
ilan açık mı, daha önce başvurmuş mu. Aynı ilana iki kere başvuramasın. Başvuru numarasını ilan ile
öğrencinin ID'sinden yap, bunu da tek bir yerde yaz.

Başvurunca şirkete bildirim gitsin, şirket öğrencinin CV'sini görebilsin, ilandaki başvuru sayısı da artsın.
Bunların hepsi aynı anda kaydedilsin, biri olup biri olmasın istemiyorum.

Şirket sırayla incelemeye alsın, mülakata çağırsın, kabul ya da red etsin. Hangi durumdan hangisine
geçileceği dokümanda yazıyor, aynısı olsun.

Kabul ederken kontenjana bak, doluysa kabul etmesin. Son kişi de alınınca ilan kendi kendine kapansın.
İki kişi aynı anda kabul edilirse kontenjan aşılmasın.

Öğrenci başvurusunu geri çekebilsin, mülakatı varsa o da iptal olsun. Testlerini de yaz.
```

## Kabul Kriterleri
_Testler ve emülatörle doğrulandı; başvuru, mülakat ve kabul 2 Ocak 2027'de telefonda canlı denendi._
- [x] Başvuru sonrası Firestore'da: başvuru, history, `applicationCount+1`, `visibleToCompanyIds`, şirket bildirimi
- [x] Kontenjanı 1 olan ilanda ikinci kabul "Kontenjan dolu" hatası veriyor ve ilan `closed`
- [x] Şirket, öğrencinin CV'sini S19'da görüyor
- [x] T-APP-01..08 geçti; rules testleri (AT-07..AT-15) hâlâ geçiyor

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-26
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 296 Flutter testi ve 53 güvenlik kuralı testi (4'ü yeni: EK-30..33) geçti, kod analizi temiz, Android
  derlemesi başarılı. Gerçek Firebase'de **henüz denenmedi**; telefon bağlı olmadığı için bu sürüm kurulmadı.
- **Oluşan dosyalar:** `lib/features/application/`, `lib/core/data/firestore_transaction_runner.dart`,
  `lib/core/widgets/bottom_action_bar.dart`; testler `test/features/application/`
- **Prompt'tan sapmalar ve nedenleri:**
  - Yalnızca kabul değil, başvuru, durum değiştirme ve geri çekme de transaction ile yazılıyor. Böylece ekrandaki bilgi
    eskimişse yanlış kayıt oluşmuyor.
  - `applicationId(...)` ayrı fonksiyon değil, `Application.idOf(postingId, studentId)`.
  - "Zaten başvurdunuz" kontrolü ID ile okuyarak değil sorguyla yapılıyor; güvenlik kuralı olmayan dokümanı okutmuyor.
  - `ApplyButton` ilan modülünden başvuru modülüne taşındı ve router'da veriliyor; ilan modülü başvuru modülünü tanımıyor.
  - Durum filtresi okunan liste üzerinde uygulanıyor; yeni bileşik indeks gerekmedi. Liste 50'şer büyüyor.
- **Sonraki prompt'a kalan (12):** "Mülakata çağır" şimdilik yalnızca durumu `interview` yapıyor; S20 (mülakat planlama)
  bu butona bağlanacak. Bildirimler yazılıyor ama ekranı 13'te.
- **Dokümanda yapılan güncellemeler:** `modules/application.md` §4, §6; `modules/README.md`

### Çalıştırma #2
- **Tarih:** 2026-12-29
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **İstek:** Projede kalan eksikleri bulup tamamlamak. Test raporundaki tek açık gereksinim FR-CAR-03'tü.
- **Sonuç:** Kariyer merkezi ve admin için S29 (Tüm Başvurular) ve S30 (salt okunur detay) eklendi. Yeni güvenlik kuralı,
  indeks ya da paket gerekmedi. Test sayıları: [07-test-report.md](../../../docs/07-test-report.md). Canlı projede henüz denenmedi.
- **Oluşan dosyalar:** `all_applications_screen.dart`, `application_filter_list.dart` (S18 ile ortak),
  `watch_all_applications_use_case.dart`
- **Dokümanda yapılan güncellemeler:** `05` §5–7, `06` §4, `modules/application.md`, `07-test-report.md`

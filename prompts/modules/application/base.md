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
[Ortak Kurallar]

Başvuru modülünü yazalım: features/application, application.md §4'teki gibi. Projenin en önemli
kısmı burası, kontenjan ve durum kurallarına çok dikkat et.

1. ApplicationStatusPolicy (saf dart): canCompanyChange(from, to), canStudentWithdraw(status),
   isFinal(status). 06 §3.1'deki tabloyla birebir aynı olsun.
2. Başvuru ID'si tek bir yardımcı fonksiyondan üretilsin: applicationId(postingId, studentId) (APP-R3).
3. apply_to_posting → §6.1'deki 3 ön kontrol + 5 yazmalı batch.
4. change_application_status → §6.2'deki batch. accepted için §6.3'teki TRANSACTION: kontenjanı kontrol
   et, son kontenjan dolunca ilanı closed / quota_full yap.
5. withdraw → §6.4, planlanmış mülakat varsa onu da cancelled yap.
6. T-APP-01..08 testlerini yaz.
```

## Kabul Kriterleri
_Testler ve emülatörle doğrulandı; gerçek Firebase'de henüz denenmedi._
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

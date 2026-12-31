# Prompt 12 – Mülakatlar Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/interview.md](../../screens/interview.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/interview.md](../../../docs/modules/interview.md)

## Amaç
Mülakat planlama, güncelleme, iptal, sonuç girme; öğrencinin mülakat listesi.

## Bağlam
- `docs/modules/interview.md`
- `docs/04-database-design.md` §3.15
- `docs/05-ui-ux-guidelines.md` §7 (S14, S20)
- `features/application/domain`, `features/notification/domain`

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [interview.md](../../../docs/modules/interview.md) §1–2 |
| Veri modeli ve koleksiyonlar | `interviews` – `04` §3.15 |
| Sınıflar, use case'ler | [interview.md](../../../docs/modules/interview.md) §4 |
| İş kuralları ve backend işlemleri | [interview.md](../../../docs/modules/interview.md) §6 |
| Ekranlar | [screens/interview.md](../../screens/interview.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [interview.md](../../../docs/modules/interview.md) §8 |
| Diğer modüllerle ilişkiler | [interview.md](../../../docs/modules/interview.md) §9 |
| Test senaryoları | [interview.md](../../../docs/modules/interview.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi mülakat kısmını yapalım.

Şirket mülakata çağırdığı öğrenciye gün ve saat versin. Online ise link, yüz yüze ise adres girsin.
Sonradan değiştirebilsin, iptal edebilsin, mülakat bitince de sonucunu yazabilsin.

Mülakat planlanınca, değişince ya da iptal olunca öğrenciye bildirim gitsin.

Kuralların hepsi mülakat dokümanında yazıyor, ona göre yap. Testlerini de yaz.
```

## Kabul Kriterleri
- [ ] Mülakat planlanınca öğrencinin bildirimlerinde ve S14'te görünüyor – _S14 ve bildirim kaydı tamam; bildirim ekranı 13'te_
- [x] Online türde link olmadan kaydedilemiyor
- [x] T-INT testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-27
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 322 Flutter testi ve 58 güvenlik kuralı testi (5'i yeni: EK-34..38) geçti, kod analizi temiz, Android
  derlemesi başarılı. Gerçek Firebase'de **henüz denenmedi**; telefon bağlı olmadığı için bu sürüm kurulmadı.
- **Oluşan dosyalar:** `lib/features/interview/`, `lib/core/widgets/app_time_field.dart`; testler `test/features/interview/`
- **Prompt'tan sapmalar ve nedenleri:**
  - Batch yerine transaction kullanıldı; başvuru bu arada geri çekildiyse mülakat planlanmıyor.
  - S12 ve S19'a "Mülakat" bölümü eklendi. Bölüm router'da veriliyor; başvuru modülü mülakat modülünü tanımıyor.
  - S14'e S11'in üstündeki ikondan gidiliyor; ana sayfa (14) henüz yok.
- **Güvenlik kuralları:** Şirket mülakatın her alanını her an değiştirebiliyordu. Tarih, süre, link/adres, sonuç zamanı ve
  sonuçlanmış mülakat denetimi `firestore.rules`'a eklendi. Gerçek projeye **henüz yüklenmedi**.
- **Bilinen sınır:** Başvuru kabul ya da reddedilince planlanmış mülakat kendiliğinden iptal olmuyor; şirket S19'dan iptal eder.
- **Dokümanda yapılan güncellemeler:** `04` §3.15, `05` §2.2 ve S14, `06` §6, `modules/interview.md`

# Prompt 13 – Bildirimler Modülü (ekran ve data katmanı)

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/notification.md](../../screens/notification.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/notification.md](../../../docs/modules/notification.md)

## Amaç
03. adımda iskeleti kurulan bildirim domain'ini tamamlamak: data katmanı, bildirim ekranı, okunmamış rozeti.

## Bağlam
- `docs/modules/notification.md`
- `docs/04-database-design.md` §3.17
- `docs/05-ui-ux-guidelines.md` §7 S23
- Mevcut `features/notification/domain`

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [notification.md](../../../docs/modules/notification.md) §1–2 |
| Veri modeli ve koleksiyonlar | `notifications` – `04` §3.17 |
| Sınıflar, use case'ler | [notification.md](../../../docs/modules/notification.md) §4 |
| İş kuralları ve backend işlemleri | [notification.md](../../../docs/modules/notification.md) §6 |
| Ekranlar | [screens/notification.md](../../screens/notification.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [notification.md](../../../docs/modules/notification.md) §8 |
| Diğer modüllerle ilişkiler | [notification.md](../../../docs/modules/notification.md) §9 |
| Test senaryoları | [notification.md](../../../docs/modules/notification.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi bildirimleri bitirelim, temelini daha önce atmıştık.

Kullanıcı kendi bildirimlerini görsün, kaç tane okunmamış var o da yazsın. Tek tek ya da hepsini birden
okundu yapabilsin, istediğini silsin.

Çok bildirim olursa kasmasın, 30'ar 30'ar gelsin. Okunmamış sayısı için de hepsini indirme, sadece sayısını al.

Testlerini de yaz.
```

## Kabul Kriterleri
_Testlerle doğrulandı; şirkete gelen bildirimler 2 Ocak 2027'de telefonda görüldü._
- [x] Başvuru durumu değişince öğrencinin rozet sayısı anında artıyor
- [x] Bildirime dokununca ilgili başvuru detayı açılıyor
- [x] T-NOT testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-27
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 335 Flutter testi ve 60 güvenlik kuralı testi (2'si yeni: EK-39, EK-40) geçti, kod analizi temiz,
  Android derlemesi başarılı. Gerçek Firebase'de **henüz denenmedi**; telefon bağlı olmadığı için bu sürüm kurulmadı.
- **Oluşan dosyalar:** `lib/features/notification/` (data, use case'ler, ekran), `lib/core/widgets/unread_badge.dart`,
  `lib/core/session/unread_notifications.dart`; testler `test/features/notification/`
- **Prompt'tan sapmalar ve nedenleri:**
  - Okunmamış sayısı `count()` ile değil canlı sorguyla alınıyor. `count()` sonucu canlı değildir; kabul kriteri ise sayının
    anında artmasını istiyor. Kota için en fazla 10 kayıt okunuyor, rozet "9+" yazıyor.
  - `UnreadBadge` `core/widgets/` içinde; `AppScaffold` bildirim modülüne bağımlı olmadan kullanıyor.
  - Göreli zaman `intl` ile değil `AppDateFormat.relative` ile yazıldı; `intl` böyle bir metin üretmiyor.
- **Düzeltilen küçük hata:** Şirketin başvuru listesinde "Daha fazla göster" listeyi başa döndürüyordu; artık yer korunuyor.
- **Dokümanda yapılan güncellemeler:** `modules/notification.md` §4, §6; `modules/README.md`

# Prompt 14 – Ana Sayfa Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/dashboard.md](../../screens/dashboard.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/dashboard.md](../../../docs/modules/dashboard.md)

## Amaç
Rol bazlı ana sayfa (S05): öğrenci, şirket, kariyer merkezi ve admin görünümleri.

## Bağlam
- `docs/modules/dashboard.md`
- `docs/05-ui-ux-guidelines.md` §7 S05
- Diğer feature'ların domain katmanları (repository arayüzleri)

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [dashboard.md](../../../docs/modules/dashboard.md) §1–2 |
| Veri modeli ve koleksiyonlar | Kendi koleksiyonu yok; diğer modüllerin verisini okur – `modules/dashboard.md` §3 |
| Sınıflar, use case'ler | [dashboard.md](../../../docs/modules/dashboard.md) §4 |
| İş kuralları ve backend işlemleri | [dashboard.md](../../../docs/modules/dashboard.md) §6 |
| Ekranlar | [screens/dashboard.md](../../screens/dashboard.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [dashboard.md](../../../docs/modules/dashboard.md) §8 |
| Diğer modüllerle ilişkiler | [dashboard.md](../../../docs/modules/dashboard.md) §9 |
| Test senaryoları | [dashboard.md](../../../docs/modules/dashboard.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi ana sayfayı yapalım. Öğrenci girince ayrı, şirket girince ayrı, kariyer merkezi ve admin girince ayrı
şeyler görsün.

Buraya yeni veri ekleme, öbür modüllerde olanı kullan.

Kartlar birbirinden bağımsız yüklensin, birinde hata çıkarsa bütün sayfa gitmesin. Testlerini de yaz.
```

## Kabul Kriterleri
_Testlerle doğrulandı; admin, şirket ve öğrenci 2 Ocak 2027'de telefonda görüldü._
- [x] 4 rolle giriş yapıldığında her biri kendi ana sayfasını görüyor
- [x] T-DASH testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-27
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 350 Flutter testi ve 61 güvenlik kuralı testi (1'i yeni: EK-41) geçti, kod analizi temiz, Android
  derlemesi başarılı. Gerçek Firebase'de **henüz denenmedi**; telefon bağlı olmadığı için bu sürüm kurulmadı.
- **Oluşan dosyalar:** `lib/features/dashboard/`, `lib/features/report/` (yalnızca sayılar); testler `test/features/dashboard/`,
  `test/features/report/`
- **Prompt'tan sapmalar ve nedenleri:**
  - 3 use case + 3 entity yerine her kart kendi verisini okuyor. Bütün sayfayı getiren tek use case, bir hata olunca bütün
    kartları düşürürdü (DASH-R2 ile çelişiyor).
  - Sayılar `report` modülüne yazıldı; 15'te aynı sınıflar kullanılacak, tekrar yazılmayacak.
- **Bilinen sınır:** `count()` sayıları canlı değildir; sayfa yeniden açılınca ya da aşağı çekilince yenilenir.
- **Dokümanda yapılan güncellemeler:** `modules/dashboard.md` §4, `modules/reporting.md` §4, `modules/README.md`

# Prompt 07 – Sabit Veriler Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/system-data.md](../../screens/system-data.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/system-data.md](../../../docs/modules/system-data.md)

## Amaç
Sektör, şehir, üniversite ve yetenek listelerinin okunması (önbellekli), formlarda kullanılacak
dropdown/çoklu seçim widget'ları ve admin yönetim ekranı.

## Bağlam
- `docs/modules/system-data.md`
- `docs/04-database-design.md` §3.18–3.21
- `docs/05-ui-ux-guidelines.md` §7 S27

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [system-data.md](../../../docs/modules/system-data.md) §1–2 |
| Veri modeli ve koleksiyonlar | `sectors`, `cities`, `universities`, `skills` – `04` §3.18–3.21 |
| Sınıflar, use case'ler | [system-data.md](../../../docs/modules/system-data.md) §4 |
| İş kuralları ve backend işlemleri | [system-data.md](../../../docs/modules/system-data.md) §6 |
| Ekranlar | [screens/system-data.md](../../screens/system-data.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [system-data.md](../../../docs/modules/system-data.md) §8 |
| Diğer modüllerle ilişkiler | [system-data.md](../../../docs/modules/system-data.md) §9 |
| Test senaryoları | [system-data.md](../../../docs/modules/system-data.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
[Ortak Kurallar]

Sabit veriler modülünü yazalım: features/system_data, system-data.md §4'teki gibi.

1. domain + data. LookupRepository sektör, şehir, üniversite ve yetenekleri okusun; admin için ekleme,
   güncelleme ve pasifleştirme metotları da olsun.
2. Riverpod provider'ları keepAlive ile önbellekte kalsın (SYS-R1), sadece isActive olanları göstersin (SYS-R2).
3. Aynı isimde kayıt kontrolü (SYS-R4) use case'in içinde olsun.
4. T-SYS-01..02 testlerini yaz.
```

## Kabul Kriterleri
- [x] Dropdown'lar seed verisini gösteriyor; ikinci açılışta ağ isteği yapılmıyor (widget testi, `seed_data.json` ile)
- [ ] Admin yeni sektör ekleyince formlarda görünüyor (testte listede görünüyor; gerçek projede denenmedi)
- [x] T-SYS-01..02 geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-25
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 130 Flutter testi geçti (26'sı yeni), `flutter analyze` temiz. Gerçek veritabanı boş olduğu için
  telefonda gerçek veriyle **henüz denenmedi**; önce ilk admin hesabı açılıp seed script'i çalıştırılmalı.
- **Oluşan dosyalar:** `lib/features/system_data/`, `lib/core/utils/turkish_text.dart`; testler
  `test/features/system_data/` ve `test/core/utils/turkish_text_test.dart`
- **Prompt'tan sapmalar ve nedenleri:**
  - Provider'lar pasif kayıtları da tutuyor, süzmeyi seçim alanları yapıyor. Böylece yönetim ekranı aynı önbelleği
    kullanıyor ve eski kayıtta seçili pasif değerin adı da görünüyor.
  - Dört model tek dosyada (`lookup_models.dart`), dört provider tek dosyada (`lookup_providers.dart`); her biri birkaç satır.
  - Listeler açılışta değil ilk ihtiyaçta okunuyor; kullanılmayan liste için okuma harcanmıyor.
- **Eklenen yardımcı:** `TurkishText`. Dart'ın hazır küçük harf ve sıralama metotları İ/I/ı ile ç, ğ, ö, ş, ü'yü
  Türkçeye uygun işlemiyor.
- **Düzeltilen tutarsızlık:** FR-ADM-05 şehirlerde de ekleme/silme istiyordu, SYS-R5 yalnızca görüntüleme diyordu;
  SYS-R5 esas alındı. FR-ADM-05'te eksik olan yetenekler eklendi.
- **Dokümanda yapılan güncellemeler:** `02` FR-ADM-05, `05` §3 ve S27, `modules/system-data.md` §4 ve §6

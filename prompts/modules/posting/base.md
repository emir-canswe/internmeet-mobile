# Prompt 10 – Staj İlanları, Arama ve Kayıtlı İlanlar Modülü

> **Bu dosya:** veri, iş kuralları ve testler. **Modülün diğer prompt'ları:** [authz.md](authz.md) (kim ne yapabilir), [screens/posting.md](../../screens/posting.md) (ekranlar).
> **Modül dokümanı:** [docs/modules/internship-posting.md](../../../docs/modules/internship-posting.md)

## Amaç
İlan CRUD, yayınlama/kapatma, arama + filtre + sayfalama, ilan detayı, kayıtlı ilanlar, kariyer merkezi kaldırma.

## Bağlam
- `docs/modules/internship-posting.md`
- `docs/04-database-design.md` §3.12, §3.16, §6
- `docs/05-ui-ux-guidelines.md` §7 (S06, S07, S13, S16, S17)
- `features/system_data`, `features/company/domain`

## Bu Modülün Gereksinimleri Nerede
| Konu | Yer |
|---|---|
| Amaç, kapsam, ilgili gereksinimler (FR) | [internship-posting.md](../../../docs/modules/internship-posting.md) §1–2 |
| Veri modeli ve koleksiyonlar | `internship_postings`, `saved_postings` – `04` §3.12, §3.16 |
| Sınıflar, use case'ler | [internship-posting.md](../../../docs/modules/internship-posting.md) §4 |
| İş kuralları ve backend işlemleri | [internship-posting.md](../../../docs/modules/internship-posting.md) §6 |
| Ekranlar | [screens/posting.md](../../screens/posting.md) |
| Yetkiler (giriş, rol, işlem) | [authz.md](authz.md) |
| Validasyon ve hata yönetimi | [internship-posting.md](../../../docs/modules/internship-posting.md) §8 |
| Diğer modüllerle ilişkiler | [internship-posting.md](../../../docs/modules/internship-posting.md) §9 |
| Test senaryoları | [internship-posting.md](../../../docs/modules/internship-posting.md) §10 |
| Kodlama standartları ve mimari | [rules/](../../rules/README.md) |

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi ilan kısmını yapalım.

Şirket ilan açsın. İsterse taslak olarak kaydetsin, isterse yayınlasın, sonra kapatabilsin.

Öğrenciler yayındaki ilanları görsün, arasın, filtrelesin, beğendiğini kaydetsin. Tarihi geçmiş ilan
listede çıkmasın. İlanlar 20'şer 20'şer gelsin, hepsi birden yüklenip kastırmasın.

Aramada Türkçe harflere dikkat et, büyük İ ile I karışmasın.

İlan başvuruya açık mı kapalı mı, bunu tek bir yerde hesapla, her ekranda ayrı ayrı yazma.

Kariyer merkezi uygunsuz ilanı kaldırabilsin, şirkete bildirim gitsin, işlem kaydına da yazılsın.

Şirket adını değiştirirse ilan yeni adıyla da aranınca çıksın, bu geçen adımdan kalmıştı.

Testlerini de yaz.
```

## Kabul Kriterleri
- [x] Misafir ilan listesini görüyor, filtre ve arama çalışıyor (test)
- [x] Onaysız şirkette "Yayınla" pasif; onaylıda ilan yayına giriyor ve listede görünüyor
- [x] 25 ilan varken liste kaydırılınca ikinci sayfa yükleniyor
- [x] T-POST testleri geçti

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-26
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Kısmen. 263 Flutter testi ve 49 güvenlik kuralı testi (4'ü yeni) geçti, `flutter analyze` kontrolü temiz,
  Android derlemesi başarılı. Kabul kriterleri testlerle doğrulandı; gerçek Firebase'deki ilanlarla **henüz denenmedi**.
- **Oluşan dosyalar:** `lib/features/posting/`, `lib/core/utils/search_keyword_builder.dart`; testler `test/features/posting/`
- **Prompt'tan sapmalar ve nedenleri:**
  - `deadline > now` ve staj türü filtresi sorguda değil, okunduktan sonra uygulanıyor. Sorguya eklemek yeni bileşik
    indeksler gerektirirdi; sorgular yüklü indekslerle sınırlı tutuldu.
  - `SearchKeywordBuilder` `core/utils/` içinde; ilan ve şirket modülleri birbirine bağımlı olmadan ikisi de kullanıyor.
  - Onaysız şirket taslak hazırlayabiliyor (POST-R2). `05` S16 butonu tamamen pasif istiyordu, düzeltildi.
  - Şirket sayfasındaki ilan listesi router'da veriliyor; şirket modülü ilan modülünü tanımıyor.
- **Bulunan açık:** Kariyer merkezinin kaldırdığı ilanı şirket yeniden yayınlayabiliyordu. `firestore.rules`'a engel eklendi
  (test: EK-27). Yeni kural gerçek projeye **henüz yüklenmedi**; o zamana kadar yalnızca uygulama engelliyor.
- **Sonraki prompt'a kalan (11):** "Başvur" butonu, "Başvuruldu" durumu, şirketin "Başvuruları gör" ekranı; kontenjan
  dolup ilan kapanınca `activePostingCount` da 1 azaltılmalı.
- **Bilinen sınırlar:** Arama tam kelimeyle çalışır. Bileşik indeksler emülatörde zorunlu olmadığı için birden çok filtrenin
  birlikte kullanımı gerçek projede denenmeli.
- **Dokümanda yapılan güncellemeler:** `04` §6, `05` §3, S16, S17; `06` §6; `modules/internship-posting.md` §4, §6, §8;
  `modules/company-management.md`, `modules/application.md` §6.3

# Prompt 10 – Staj İlanları: Ekranlar

> Bu dosya 10 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/posting/base.md) ve [authz.md](../modules/posting/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/posting/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S06 | İlan Listesi, Arama ve Filtre | `/postings` | herkes | `posting_list_screen.dart` |
| S07 | İlan Detayı | `/postings/:id` | herkes | `posting_detail_screen.dart` |
| S13 | Kayıtlı İlanlar | `/saved` | student | `saved_postings_screen.dart` |
| S16 | İlanlarım | `/company/postings` | company | `company_postings_screen.dart` |
| S17 | İlan Oluştur / Düzenle | `/company/postings/new`, `/company/postings/:id/edit` | company | `posting_form_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S06, S07, S13, S16, S17)
- [design-system.md](design-system.md)

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

İlan ekranlarını yapalım.

İlan listesinde arama ve filtre olsun, aşağı kaydırdıkça yenileri gelsin.

İlana girince alttaki buton duruma göre değişsin. Misafirse giriş yap desin, CV'si eksikse onu tamamlatsın,
başvurduysa başvurdun yazsın, ilan kapalıysa onu göstersin. "Başvur" şimdilik boş dursun, başvuru
modülünde bağlarız.

Öğrencinin kaydettiği ilanlar için de bir ekran olsun.

Şirket kendi ilanlarını yayında, taslak, kapalı diye ayrı görsün. İlan yazarken ister taslak kaydetsin
ister yayınlasın.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/posting/presentation/posting_screens_test.dart`._
- [x] Sonuç yoksa "Filtreleri temizle" görünür (T-POST-06)
- [x] 25 ilanda kaydırınca ikinci sayfa yüklenir
- [x] Kontenjan doluysa buton pasiftir
- [x] Onaysız şirkette "Yayınla" pasif, taslak kaydedilebilir
- [x] Kaydırarak kaldırılan ilan "Geri al" ile geri gelir
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/posting/base.md) içinde.

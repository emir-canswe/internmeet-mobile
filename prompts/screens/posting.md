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
[Ortak Kurallar]

İlan ekranlarını yapalım (05 §7 S06, S07, S13, S16, S17).

1. S06: arama + filtre bottom sheet'i + sonsuz kaydırma.
2. S07: 05 §7 S07'deki bütün durumlara göre alttaki buton değişsin; "Başvur" şimdilik ApplyButton'da
   placeholder callback olsun.
3. S13: kayıtlı ilanlar.
4. S16: 3 sekme (yayında / taslak / kapalı).
5. S17: taslak kaydet / yayınla.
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

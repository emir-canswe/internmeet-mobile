# Prompt 07 – Sabit Veriler: Ekranlar

> Bu dosya 07 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/system-data/base.md) ve [authz.md](../modules/system-data/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/system_data/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S27 | Sabit Veri Yönetimi | `/admin/lookups` | admin | `system_data_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S27)
- [design-system.md](design-system.md)

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Bu listelerin ekranını ve formlardaki seçme yerlerini yapalım.

Formlarda şehir, üniversite, sektör seçerken liste açılsın, içinde arama da olsun. Yeteneklerden birden
fazla seçilebilsin.

Admin için de dört sekmeli bir ekran olsun, oradan eklesin, düzeltsin, pasif yapsın. Pasif yapmadan önce
emin misin diye sorsun. Şehirler zaten belli, onlara dokunulmasın, sadece görünsün.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/system_data/presentation/system_data_screens_test.dart`._
- [x] Arama yapılıp seçilir; ikinci açılışta yeniden okunmaz
- [x] Dört sekme başlangıç verisini gösterir, şehirler salt okunur
- [x] Aynı isim reddedilir, üniversite eklerken şehir zorunlu
- [x] Küçük ekranda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/system-data/base.md) içinde.

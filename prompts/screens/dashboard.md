# Prompt 14 – Ana Sayfa: Ekranlar

> Bu dosya 14 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/dashboard/base.md) ve [authz.md](../modules/dashboard/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/dashboard/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S05 | Ana Sayfa | `/home` | giriş yapmış herkes | `home_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S05)
- [design-system.md](design-system.md)

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Ana sayfanın ekranını yapalım.

Kim girdiyse ona göre sayfa açılsın. Aşağı çekince yenilensin.

Şirket daha onaylanmadıysa ya da reddedildiyse üstte bunu yazsın, ilanı niye yayınlanmıyor diye
düşünmesin.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/dashboard/home_screen_test.dart`._
- [x] Her rol kendi ana sayfasını görür (T-DASH-01)
- [x] Onay bekleyen şirkette uyarı görünür, "Yeni ilan" pasiftir (T-DASH-02)
- [x] Bir kart yüklenemese de diğerleri görünür (T-DASH-03)
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/dashboard/base.md) içinde.

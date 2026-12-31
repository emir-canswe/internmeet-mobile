# Prompt 09 – Şirket Yönetimi: Ekranlar

> Bu dosya 09 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/company/base.md) ve [authz.md](../modules/company/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/company/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S08 | Şirket Sayfası | `/companies/:id` | herkes | `company_public_screen.dart` |
| S15 | Şirket Profili | `/company/profile` | company | `company_profile_screen.dart` |
| S21 | Şirket Onayları | `/career/company-approvals` | career_center, admin | `company_approvals_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S08, S15, S21)
- [design-system.md](design-system.md)

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şirket ekranlarını yapalım.

Şirket bilgilerini doldurduğu bir form olsun, üstünde de durumu yazsın: onay bekliyor, onaylandı ya da
reddedildi. Reddedildiyse sebebi de görünsün.

Herkesin görebileceği bir şirket sayfası olsun, orada yayındaki ilanları da çıksın. İlanları sonraki
adımda ekleriz.

Kariyer merkezi için de bekleyen, onaylanan, reddedilen diye üç sekme olsun, şirkete dokununca açılıp
inceleyebilsin.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/company/presentation/company_screens_test.dart`._
- [x] Onaysız şirkette "Onay bekleniyor" banner'ı görünür (T-COMP-06)
- [x] Reddedilen şirket gerekçeyi görür, düzeltip yeniden gönderir
- [x] Red için gerekçe zorunludur
- [x] Herkese açık sayfada vergi no ve adres görünmez
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/company/base.md) içinde.

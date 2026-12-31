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
[Ortak Kurallar]

Şirket ekranlarını yapalım (05 §7 S08, S15, S21).

1. S15: şirket formu, üstte durum banner'ı (onay bekliyor / onaylı / reddedildi + gerekçe).
2. S08: herkese açık şirket sayfası. Şirketin yayındaki ilanlarını da listele (10'da eklenecek).
3. S21: 3 sekme (bekleyen / onaylanan / reddedilen) + inceleme bottom sheet'i.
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

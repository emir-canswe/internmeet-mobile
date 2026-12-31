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
[Ortak Kurallar]

Sabit verilerin ekranını ve seçim alanlarını yapalım (05 §7 S27).

1. Formlarda kullanılacak widget'lar: LookupDropdown<T> (arama destekli) ve SkillMultiSelect.
2. S27 ekranı: 4 sekme, ekle/düzenle bottom sheet'i, pasifleştir (ConfirmDialog). Şehirler sadece
   görüntülensin (SYS-R5).
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/system_data/presentation/system_data_screens_test.dart`._
- [x] Arama yapılıp seçilir; ikinci açılışta yeniden okunmaz
- [x] Dört sekme başlangıç verisini gösterir, şehirler salt okunur
- [x] Aynı isim reddedilir, üniversite eklerken şehir zorunlu
- [x] Küçük ekranda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/system-data/base.md) içinde.

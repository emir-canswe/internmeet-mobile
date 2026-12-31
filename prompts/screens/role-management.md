# Prompt 17 – Rol ve Yetki Yönetimi: Ekranlar

> Bu dosya 17 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/role-management/base.md) ve [authz.md](../modules/role-management/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/role_management/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S26 | Rol ve Yetki Yönetimi | `/admin/roles` | admin | `role_management_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S26)
- [design-system.md](design-system.md)

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Rol ve yetki ekranını yapalım.

Rolleri görsün, birini seçince hangi yetkileri var tablo gibi çıksın, kutucuğa basıp açıp kapatsın.

Kapatılmaması gereken yetkiler kilitli görünsün, basınca da değişmesin.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/role_management/role_management_screen_test.dart`._
- [x] Öğrencinin kaydetme yetkisi kaldırılır ve geri verilir
- [x] Admin rolünde kilitli yetkilere dokunulamaz
- [x] Kayıt hatasında kutu eski halinde kalır
- [x] Küçük ekranda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/role-management/base.md) içinde.

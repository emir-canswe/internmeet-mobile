# Prompt 16 – Kullanıcı Yönetimi: Ekranlar

> Bu dosya 16 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/user-management/base.md) ve [authz.md](../modules/user-management/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/user_management/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S25 | Kullanıcı Yönetimi | `/admin/users` | admin | `user_management_screen.dart` |
| S28 | İşlem Kayıtları | `/admin/audit-logs` | admin | `audit_logs_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S25, S28)
- [design-system.md](design-system.md)

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Kullanıcı yönetimi ekranlarını yapalım.

Admin e-postaya göre arasın, role göre filtrelesin. Kullanıcıya dokununca alttan açılsın, oradan rolünü
değiştirsin ya da hesabını kapatsın. Kendi hesabında bu butonlar çıkmasın.

İşlem kayıtları için de ayrı ekran olsun, ne yapıldığına göre filtrelensin, sadece bakılsın.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/user_management/presentation/user_management_screens_test.dart`._
- [x] Rol onayla değişir, kart yerinde güncellenir
- [x] Şirket yetkilisinin rolü değişirken uyarılır
- [x] Admin kendi hesabında butonları görmez
- [x] İşlem kaydında işlem, hedef, yapan ve tarih görünür
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/user-management/base.md) içinde.

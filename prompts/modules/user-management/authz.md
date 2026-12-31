# Prompt 16 – Kullanıcı Yönetimi: Yetkiler (authz)

> Bu dosya 16 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/user-management.md](../../screens/user-management.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §6 (`users`, `audit_logs` blokları)
- `docs/modules/user-management.md` USR-R3, USR-R5
- `docs/modules/user-management.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Admin | Kullanıcıları listeler, rolünü değiştirir, pasifleştirir; işlem kayıtlarını okur |
| Kariyer merkezi | Kullanıcı bilgisini okur, değiştiremez; işlem kaydı yazar ama okuyamaz |
| Şirket, öğrenci | Yalnızca kendi hesabını okur; rolünü değiştiremez |
| Misafir | Erişemez |

**Sayfa erişimi:** `/admin/users` (`user.read`) ve `/admin/audit-logs` (`audit.read`) yalnızca admin.

## Prompt
```text
[Ortak Kurallar]

Kullanıcı yönetiminin yetkilerini yaz.

1. Rol değiştirme ve pasifleştirmeyi yalnızca admin yapabilsin. Kimse kendi role, isActive ve companyId
   alanını değiştiremesin (DB-06). Tek istisna: öğrenci ve şirket hesabını kapatırken isActive = false.
2. Admin kendi rolünü ve aktifliğini değiştiremesin, son aktif admin kalsın (USR-R3, USR-R5). Bunu use
   case'te kontrol et, ekranda da butonları gizle.
3. Kullanıcı listesini personel dışında kimse okuyamasın. Kullanıcı dokümanı silinemesin.
4. audit_logs: kayıt ekleyen actorId'yi kendi uid'siyle yazsın; yalnızca admin okusun; kayıtlar
   değiştirilemesin ve silinemesin, admin bile silemesin (DB-11).
5. Pasif kullanıcının hiçbir şey yazamadığını test et.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Kullanıcı kendi rolünü yükseltemez – AT-01, AT-02
- [x] Admin işlem kaydını silemez – AT-19, EK-44
- [x] Pasif kullanıcı işlem yapamaz – AT-20
- [x] Rol değişikliği kayıtla yazılır, listeyi yalnızca personel okur – EK-43
- [x] Admin kendini değiştiremez, son admin kalır – T-USR-01, T-USR-02

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 16 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).

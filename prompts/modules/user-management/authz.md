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
Önce rules klasöründeki kurallara bak, onlara göre yap.

Kullanıcı yönetiminde kim ne yapabilir onu ayarlayalım.

Rol değiştirmeyi ve hesap kapatmayı sadece admin yapsın. Kimse kendi rolünü yükseltemesin. Öğrenci ile
şirket sadece kendi hesabını kapatabilsin, o kadar.

Admin kendine dokunamasın, son admin de silinmesin. Kendi kartında o butonları hiç gösterme.

Kullanıcı listesini öğrenci ile şirket göremesin. Kullanıcı kaydı silinemesin.

İşlem kayıtlarını sadece admin görsün ama admin bile değiştiremesin, silemesin.

Hesabı kapatılan kişi hiçbir şey yazamıyor mu, onu da test et.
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

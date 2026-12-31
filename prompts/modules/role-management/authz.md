# Prompt 17 – Rol ve Yetki Yönetimi: Yetkiler (authz)

> Bu dosya 17 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/role-management.md](../../screens/role-management.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §5
- `docs/modules/role-management.md` ROLE-R2, ROLE-R4, ROLE-R5
- `docs/modules/role-management.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Admin | Rollerin yetkilerini açar, kapatır; kendi rolünün iki kilitli yetkisi hariç |
| Giriş yapmış diğer roller | Rol tanımlarını okur; uygulama kendi yetkilerini buradan öğrenir |
| Misafir | Veritabanından okumaz; kod içindeki varsayılan yetkiler kullanılır |

**Sayfa erişimi:** `/admin/roles` yalnızca admin; yetki `role.update`.

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Rol yönetiminde kim ne yapabilir onu ayarlayalım.

Rolleri giriş yapan herkes okuyabilsin ama sadece admin değiştirsin, kimse silemesin.

Admin yanlışlıkla kendi yetkisini kapatıp kendini kilitlemesin, buna izin verme.

Bir yetki kapanınca hem menüden gitsin, hem buton kaybolsun, hem de o sayfaya giremesin.

Yetki değişince kim değiştirdi işlem kaydına yazılsın.

Unutma, buton gizlemek yetmez. Asıl kontrol sunucuda olsun.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Roller silinemez – EK-19
- [x] Yetkiyi yalnızca admin, işlem kaydıyla değiştirir – EK-45
- [x] Kilitli iki yetki kaldırılamaz – T-ROLE-03
- [x] Yetki kalkınca sayfa kapanır – `test/core/router/route_guard_test.dart`

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 17 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).

# Prompt 09 – Şirket Yönetimi: Yetkiler (authz)

> Bu dosya 09 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/company.md](../../screens/company.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §6 (`companies`, `company_members` blokları)
- `docs/modules/company-management.md` COMP-R1..R6
- `docs/modules/company-management.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Şirket yetkilisi | Bir şirket oluşturur, kendi bilgilerini düzenler. Kendini onaylayamaz |
| Kariyer merkezi, admin | Yalnızca onay alanlarını değiştirir: onaylar ya da gerekçeyle reddeder |
| Öğrenci, misafir | Yalnızca onaylı şirketleri görür |

**Sayfa erişimi:** `/company/*` yalnızca şirket; `/career/company-approvals` kariyer merkezi ve admin, yetki `company.approve`.

## Prompt
```text
[Ortak Kurallar]

Şirket modülünün yetkilerini yaz.

1. Şirket kaydı her zaman pending başlasın; onay alanlarıyla (reviewedBy, reviewedAt, rejectionReason)
   gelen kayıt reddedilsin (FR-COMP-02). Kullanıcının ikinci şirketi olamasın (COMP-R2).
2. Şirket kendi status alanını yalnızca rejected → pending yapabilsin (COMP-R6), approved yapamasın.
3. Kariyer merkezi ve admin yalnızca onay alanlarını değiştirebilsin. Reddederken en az 10 karakter
   gerekçe zorunlu olsun, reviewedBy kendi uid'si olsun.
4. Onaylı olmayan şirketi yalnızca kendi yetkilisi, kariyer merkezi ve admin okuyabilsin.
5. Şirket dokümanı silinemesin.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Kariyer merkezi şirketi onaylar – AT-17
- [x] Şirket kendini onaylayamaz – AT-18
- [x] Şirket kendini onaylı olarak kaydedemez – EK-18
- [x] Gerekçesiz red reddedilir – EK-17
- [x] Reddedilen şirket düzenleyip yeniden gönderir – EK-08

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 09 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).

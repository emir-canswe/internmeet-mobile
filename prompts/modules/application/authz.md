# Prompt 11 – Başvurular: Yetkiler (authz)

> Bu dosya 11 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/application.md](../../screens/application.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §3.1 (durum geçişleri), §6 (`applications` bloğu)
- `docs/04-database-design.md` DB-01..DB-05, DB-09
- `docs/modules/application.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Öğrenci | Başvurur, yalnızca kendi başvurularını görür, sonuçlanmamış olanı geri çeker |
| Şirket yetkilisi | Yalnızca kendi ilanlarına gelen başvuruları görür ve durumunu değiştirir |
| Kariyer merkezi, admin | Bütün başvuruları okur, değiştiremez (FR-CAR-03) |
| Misafir | Erişemez |

**Sayfa erişimi:** `/applications/*` yalnızca öğrenci; `/company/applications` ve `/company/applicants/*` yalnızca şirket; `/career/applications` kariyer merkezi ve admin. Hepsi `application.read` ister.

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Başvuruda kim ne yapabilir onu ayarlayalım. Sadece uygulamada değil sunucuda da kontrol olsun, biri
uygulamayı atlatıp veritabanına kendisi yazmaya kalkarsa engellensin.

Öğrenci sadece kendi adına başvursun. CV'si eksikse, ilan yayında değilse, tarihi geçmişse ya da
kontenjan dolmuşsa başvuramasın. Aynı ilana ikinci başvuruyu da kabul etme.

Öğrenci başvurusunu sadece geri çekebilsin, kendini kabul edemesin.

Şirket sadece kendine gelen başvuruları görsün. Beklemedeki başvuruyu direkt kabul edemesin, sırayla gitsin.
Kabul edince ilandaki kabul sayısı da artmıyorsa reddet.

Kariyer merkezi ile admin hepsini görsün ama değiştiremesin. Durum geçmişini de kimse sonradan
değiştiremesin, silemesin.

Hem izin verilenlerin hem reddedilenlerin testini yaz.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] İkinci başvuru, eksik CV, geçmiş tarih reddedilir – AT-07, AT-08, AT-09
- [x] Şirket başka şirketin başvurusunu okuyamaz – AT-10
- [x] Dolu kontenjanda kabul ve pending → accepted reddedilir – AT-12, AT-13
- [x] Öğrenci kendini kabul edemez, geri çekebilir – AT-14, AT-15
- [x] Durum geçmişine gerçekle uyuşmayan kayıt yazılamaz – EK-15
- [x] Personel listeler ve inceler, değiştiremez – EK-46

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 11 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).

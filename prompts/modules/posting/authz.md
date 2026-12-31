# Prompt 10 – Staj İlanları: Yetkiler (authz)

> Bu dosya 10 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/posting.md](../../screens/posting.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §6 (`internship_postings`, `saved_postings` blokları)
- `docs/modules/internship-posting.md` POST-R2, R9, R10
- `docs/modules/internship-posting.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Şirket yetkilisi | Kendi ilanlarını yönetir; yayınlamak için şirketi onaylı olmalı |
| Kariyer merkezi | İlanı yalnızca yayından kaldırır |
| Admin | Bütün ilanları okur. Kural, personel olduğu için ona da yayından kaldırma izni verir |
| Öğrenci | Yayındaki ilanları görür, kaydeder |
| Misafir | Yalnızca yayındaki ilanları görür |

**Sayfa erişimi:** `/postings` herkese açık; `/company/postings` yalnızca şirket (`posting.read`, yeni ilan `posting.create`, düzenleme `posting.update`); `/saved` yalnızca öğrenci (`saved.read`).

## Prompt
```text
[Ortak Kurallar]

İlan modülünün yetkilerini yaz.

1. Misafir ve öğrenci yalnızca status == published ilanları okuyabilsin; taslak ve kapalı ilan görünmesin.
2. Şirket yalnızca kendi companyId'siyle ilan açsın. Onaysız şirket taslak kaydedebilsin ama
   yayınlayamasın (DB-08, POST-R2).
3. Kontenjan kabul sayısının altına inmesin. Başvurusu olan ilan silinemesin (POST-R9).
4. applicationCount'u şirket değiştiremesin; yalnızca aynı işlemde gerçekten yeni bir başvuru oluşuyorsa
   1 artsın (DB-03).
5. Kariyer merkezi ilanı yalnızca kapatabilsin (closed / by_career_center), içeriğini değiştiremesin.
   Şirket, bu şekilde kaldırılan ilanı yeniden yayınlayamasın.
6. Kayıtlı ilanları yalnızca sahibi olan öğrenci okusun, eklesin, silsin.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Misafir yayındakileri listeler, filtresiz okuyamaz – AT-03, AT-04
- [x] Onaysız şirket yayınlayamaz, onaylı şirket yayınlar – AT-05, AT-06
- [x] Kaldırılan ilan yeniden yayınlanamaz – EK-27
- [x] Başvuru sayacı elle değiştirilemez – EK-11, EK-12
- [x] Başkasının kayıtlı ilanları görülemez – EK-29

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 10 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).

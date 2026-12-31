# Prompt 08 – Öğrenci CV: Yetkiler (authz)

> Bu dosya 08 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/student-cv.md](../../screens/student-cv.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §6 (`student_profiles` bloğu)
- `docs/modules/student-cv.md` CV-R6
- `docs/modules/student-cv.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Öğrenci | Yalnızca kendi CV'sini okur, ekler, düzenler, siler |
| Şirket | Yalnızca kendisine başvuran öğrencinin CV'sini okur (FR-CV-09) |
| Kariyer merkezi, admin | Bütün CV'leri okur, değiştiremez |
| Misafir | Erişemez |

**Sayfa erişimi:** `/profile/cv` yalnızca öğrenci; yetki `cv.read`, form sayfası `cv.update`.

## Prompt
```text
[Ortak Kurallar]

CV'nin yetkilerini yaz. CV kişisel veri, burada dikkatli ol.

1. firestore.rules: öğrenci yalnızca kendi student_profiles dokümanını ve alt koleksiyonlarını (eğitim,
   deneyim, yetenek, sertifika, dil) yazabilsin.
2. Şirket, CV'yi yalnızca öğrencinin visibleToCompanyIds listesinde kendi companyId'si varsa okuyabilsin.
   Bu alanı CV modülü değil, başvuru modülü başvuru anında dolduruyor (CV-R6).
3. Kariyer merkezi ve admin okusun, değiştiremesin. Misafir hiç okuyamasın.
4. Profil dokümanı silinemesin. Alt koleksiyon adlarını tek tek yaz, bilinmeyen ada izin verme.
5. Hem izin verilen hem reddedilen halleri test et.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Şirket, başvurmamış öğrencinin CV'sini okuyamaz – AT-11
- [x] Şirket, kendisine başvuran öğrencinin CV'sini okur – EK-05
- [x] Öğrenci CV'sini kaydeder – EK-23
- [x] Misafir CV okuyamaz – EK-20

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 08 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).

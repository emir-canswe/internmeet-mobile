# Prompt 05 – Firestore Security Rules ve Testleri

## Amaç
Backend tarafı yetkilendirmeyi uygulamak ve 20 yetkilendirme senaryosunu otomatik testlerle kanıtlamak.
**Hoca kriteri:** "Yetkilendirme kurallarının backend tarafında da uygulanması."

## Bağlam
- `docs/06-authentication-authorization.md` (tamamı – özellikle §3, §3.1, §6, §7)
- `docs/04-database-design.md` §5 (DB-01..DB-12)

## Prompt
```text
[Ortak Kurallar]

Şimdi firestore güvenlik kurallarını ve testlerini yazalım. Hoca özellikle yetkinin backend'de de
kontrol edilmesini istiyor, burası önemli.

1. firestore.rules → 06 §6'daki taslağı temel al. Taslakta sözdizimi hatası varsa düzelt ama neyi
   değiştirdiysen en sonda "Dokümandan Sapmalar" başlığı altında yaz. Bunlara ek olarak:
   - createdAt / updatedAt alanları request.time'a eşit mi kontrol et (DB-12).
   - Zorunlu alanlar var mı ve tipleri doğru mu kontrol eden yardımcı fonksiyonlar yaz (validPosting(data)
     gibi), en azından users, companies, internship_postings ve applications için.
2. test/rules/ klasörü (Node.js): package.json (@firebase/rules-unit-testing, mocha) ve rules.test.js.
   06 §7'deki AT-01'den AT-20'ye kadar her senaryo ayrı bir test olsun. Test adı senaryo numarasıyla
   başlasın, mesela "AT-07 öğrenci aynı ilana ikinci kez başvuramaz".
3. Testlerin emulator'de nasıl çalıştırılacağını (firebase emulators:exec) test/rules/README.md'ye yaz.
```

## Kabul Kriterleri
- [ ] `firebase emulators:exec --only firestore "npm test --prefix test/rules"` → 20/20 geçti
- [ ] Kurallar 06 §6'dan saptıysa sapma `06` dokümanına işlendi
- [ ] `firebase deploy --only firestore:rules` hatasız

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._

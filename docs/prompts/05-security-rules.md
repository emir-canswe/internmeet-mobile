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

Görev: firestore.rules dosyasını ve kural testlerini yaz.

1. firestore.rules: 06 §6'daki taslağı esas al. Taslakta sözdizimi hatası varsa düzelt ve
   değişikliği "Dokümandan Sapmalar" başlığı altında açıkla. Ek olarak:
   - createdAt/updatedAt alanlarının request.time'a eşit olduğunu doğrula (DB-12).
   - Zorunlu alanların varlığını ve tiplerini 04 §3'e göre kontrol eden yardımcı fonksiyonlar
     (ör. validPosting(data)) yaz; en az users, companies, internship_postings, applications için.
2. test/rules/ klasörü (Node.js): package.json (@firebase/rules-unit-testing, mocha),
   rules.test.js içinde 06 §7'deki AT-01..AT-20 senaryolarının HER BİRİ ayrı bir test.
   Test adı senaryo kimliğiyle başlasın: "AT-07 öğrenci aynı ilana ikinci kez başvuramaz".
3. Testlerin emulator'e karşı nasıl çalıştırılacağını (firebase emulators:exec) test/rules/README.md'ye yaz.
```

## Kabul Kriterleri
- [ ] `firebase emulators:exec --only firestore "npm test --prefix test/rules"` → 20/20 geçti
- [ ] Kurallar 06 §6'dan saptıysa sapma `06` dokümanına işlendi
- [ ] `firebase deploy --only firestore:rules` hatasız

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._

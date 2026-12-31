# Prompt 05 – Yetkilendirme (Authorization): Firestore Security Rules ve Testleri

> **Bu dosya:** bütün projenin sunucu tarafı yetkisi. Kimlik doğrulama: [authentication.md](authentication.md).
> Rol ve yetkileri uygulamadan yönetme: [modules/role-management](../modules/role-management/base.md).

## Amaç
Backend tarafı yetkilendirmeyi uygulamak ve 20 yetkilendirme senaryosunu otomatik testlerle kanıtlamak.
**Hoca kriteri:** "Yetkilendirme kurallarının backend tarafında da uygulanması."

## Bağlam
- `docs/06-authentication-authorization.md` (tamamı – özellikle §3, §3.1, §6, §7)
- `docs/04-database-design.md` §5 (DB-01..DB-12)

## Yetki İki Katmanda Uygulanır
| Katman | Nerede | Ne işe yarar |
|---|---|---|
| Uygulama | `route_guard.dart` (sayfa), `role_gate.dart` (buton, menü), `permission_service.dart` (rolün yetkileri) | Kullanıcı yapamayacağı işlemi görmez |
| Sunucu | `firestore.rules` | Yetkisiz okuma ve yazmayı reddeder. **Asıl güvenlik budur** |

## Modüllerin Yetki Prompt'ları
| Modül | Dosya |
|---|---|
| Sabit veriler | [authz.md](../modules/system-data/authz.md) |
| Öğrenci CV | [authz.md](../modules/student-cv/authz.md) |
| Şirket | [authz.md](../modules/company/authz.md) |
| İlanlar | [authz.md](../modules/posting/authz.md) |
| Başvurular | [authz.md](../modules/application/authz.md) |
| Mülakatlar | [authz.md](../modules/interview/authz.md) |
| Bildirimler | [authz.md](../modules/notification/authz.md) |
| Ana sayfa | [authz.md](../modules/dashboard/authz.md) |
| Raporlar | [authz.md](../modules/reporting/authz.md) |
| Kullanıcı yönetimi | [authz.md](../modules/user-management/authz.md) |
| Rol ve yetki | [authz.md](../modules/role-management/authz.md) |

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
- [x] `firebase emulators:exec --only firestore "npm test --prefix test/rules"` → 20/20 geçti
- [x] Kurallar 06 §6'dan saptıysa sapma `06` dokümanına işlendi
- [x] `firebase deploy --only firestore:rules` hatasız

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-25
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Başarılı. AT-01..AT-20 ve 20 ek test geçti (40/40). Kurallar gerçek projeye yüklendi.
- **Oluşan dosyalar:** `firestore.rules`, `test/rules/` (`package.json`, `package-lock.json`, `rules.test.js`, `README.md`)
- **Dokümanda yapılan güncellemeler:** `06` §3 (interviews satırı), §6 (kural kodu), §6.1, §6.2 (Dokümandan Sapmalar)
- **Notlar:** firebase-tools 16 Java 25 istediği için 15 kullanıldı.
- **Sonradan büyüdü:** Modüller yazıldıkça ek testler eklendi; 29 Aralık'ta 66 testin 66'sı geçti
  ([test raporu](../../docs/07-test-report.md)). Son kurallar 28 Aralık'ta gerçek projeye yüklendi.

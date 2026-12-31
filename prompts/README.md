# Prompt'lar

Uygulamayı geliştirirken yapay zekâya verilen prompt'lar. Tek bir büyük prompt yerine **konusuna göre klasörlere** ayrıldı;
bir modülün verisi, yetkisi ve ekranı ayrı dosyalardadır.

```
prompts/
├── rules/       # her prompt'un başına eklenen ortak kurallar
├── setup/       # proje, dokümanlar, Firebase, ortak altyapı, başlangıç verisi
├── security/    # authentication.md (kimlik doğrulama), authorization.md (yetkilendirme)
├── modules/     # her modülün klasöründe:
│   └── <modül>/
│       ├── base.md     # amaç, veri, iş kuralları, testler, çalıştırma kaydı
│       └── authz.md    # bu modülde kim ne yapabilir
├── screens/     # her modülün ekranları + ortak tasarım dili
└── quality/     # testler ve performans
```

## Gereksinimden Koda Nasıl Gidiliyor
**Örnek: kontenjan kontrolü (FR-APP-07)**

| Adım | Nerede |
|---|---|
| 1. Gereksinim | [02-functional-requirements.md](../docs/02-functional-requirements.md) → FR-APP-07 |
| 2. İş kuralı | [application.md](../docs/modules/application.md) §6.3 |
| 3. Prompt | [application/base.md](modules/application/base.md) → "Kabul ederken kontenjana bak", [authz.md](modules/application/authz.md) |
| 4. Kod | `application_repository_impl.dart` → `_addAcceptance`, `firestore.rules` → `companyDecides` |
| 5. Test | T-APP-04, AT-12 → [07-test-report.md](../docs/07-test-report.md) |

## Kullanım
1. [rules/](rules/README.md) içindeki kuralları ver; prompt'ların ilk satırı bunlara gönderir.
2. Prompt dosyasının **Bağlam** bölümündeki dokümanları ekle.
3. Modülde sıra: `base.md` → `authz.md` → `screens/<modül>.md`.
4. Üretilen kodu incele → `flutter analyze` → `flutter test` → kabul kriterlerini tek tek kontrol et.
5. Çalıştırma Kaydı'nı doldur. Kod dokümandan saptıysa ya kodu düzelt ya da önce dokümanı güncelle.

## Prompt Listesi ve Durum
Numaralar geliştirme sırasıdır; dokümanlarda "Prompt 11" gibi geçer.

### Kurulum, güvenlik ve kalite
| # | Prompt | Durum |
|---|---|---|
| 00 | [setup/project-setup.md](setup/project-setup.md) | ✅ Tamamlandı |
| 01 | [setup/pdd-documentation.md](setup/pdd-documentation.md) | ✅ Tamamlandı |
| 02 | [setup/firebase-setup.md](setup/firebase-setup.md) | ✅ Tamamlandı |
| 03 | [setup/core-infrastructure.md](setup/core-infrastructure.md) | ✅ Tamamlandı |
| 04 | [setup/database-seed.md](setup/database-seed.md) | ✅ Tamamlandı (31 Aralık'ta canlıya yüklendi) |
| 05 | [security/authorization.md](security/authorization.md) | ✅ Tamamlandı |
| 06 | [security/authentication.md](security/authentication.md) · [ekranlar](screens/auth.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| – | [screens/design-system.md](screens/design-system.md) | ✅ Tamamlandı |
| – | [quality/performance.md](quality/performance.md) | ✅ Tamamlandı |
| 18 | [quality/testing.md](quality/testing.md) | 🔶 Testler geçti; uçtan uca testler telefonda çalıştırılmadı |

### Modüller
| # | Modül | Veri ve kurallar | Yetki | Ekranlar | Durum |
|---|---|---|---|---|---|
| 07 | Sabit veriler | [base](modules/system-data/base.md) | [authz](modules/system-data/authz.md) | [ekranlar](screens/system-data.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 08 | Öğrenci CV | [base](modules/student-cv/base.md) | [authz](modules/student-cv/authz.md) | [ekranlar](screens/student-cv.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 09 | Şirket | [base](modules/company/base.md) | [authz](modules/company/authz.md) | [ekranlar](screens/company.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 10 | İlanlar | [base](modules/posting/base.md) | [authz](modules/posting/authz.md) | [ekranlar](screens/posting.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 11 | Başvurular | [base](modules/application/base.md) | [authz](modules/application/authz.md) | [ekranlar](screens/application.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 12 | Mülakatlar | [base](modules/interview/base.md) | [authz](modules/interview/authz.md) | [ekranlar](screens/interview.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 13 | Bildirimler | [base](modules/notification/base.md) | [authz](modules/notification/authz.md) | [ekranlar](screens/notification.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 14 | Ana sayfa | [base](modules/dashboard/base.md) | [authz](modules/dashboard/authz.md) | [ekranlar](screens/dashboard.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 15 | Raporlar | [base](modules/reporting/base.md) | [authz](modules/reporting/authz.md) | [ekranlar](screens/reporting.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 16 | Kullanıcı yönetimi | [base](modules/user-management/base.md) | [authz](modules/user-management/authz.md) | [ekranlar](screens/user-management.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |
| 17 | Rol ve yetki | [base](modules/role-management/base.md) | [authz](modules/role-management/authz.md) | [ekranlar](screens/role-management.md) | 🔶 Kodlandı, testleri geçti; telefonda canlı deneme kaldı |

> Bazı parçalar sırasından önce hazırlandı: bildirim ve işlem kaydı sınıflarını başka modüller de kullandığı için
> iskeletleri 03'te yazıldı, ekranları 13 ve 16'da tamamlandı.

## Bu Yapı Nasıl Oluştu
Prompt'lar ilk başta modül başına tek dosyaydı (`docs/prompts/00…18`) ve **kod o hâlleriyle yazdırıldı**. 31 Aralık
2026'da hocanın önerdiği yapıya göre klasörlere bölündü:
- `base.md` ve `screens/` içindeki istekler eski dosyalardan taşındı.
- `authz.md` dosyaları o gün yazıldı. İstekler önceden 05 numaralı prompt'ta ve `docs/06`'da dağınıktı.
- Çalıştırma kayıtları olduğu gibi `base.md` içinde kaldı. Bölme sırasında uygulama kodu değişmedi.
- Aynı gün prompt metinleri sade bir dille yeniden yazıldı; teknik ayrıntılar `docs/` içinde. Kayıtlardaki
  sonuçlar ilk metinlerle alındı, o metinler git geçmişinde duruyor.

## Çalıştırma Kaydı Şablonu
```markdown
### Çalıştırma #N
- **Tarih:**
- **Araç / model:**
- **Verilen bağlam:**
- **Sonuç:** Başarılı / Kısmen / Başarısız
- **Oluşan dosyalar:**
- **Elle yapılan düzeltmeler:**
- **Dokümanda yapılan güncellemeler:**
- **Notlar:**
```

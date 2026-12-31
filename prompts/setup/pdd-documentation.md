# Prompt 01 – PDD Dokümantasyonu

## Amaç
Kod yazmadan önce projenin analiz, gereksinim, veritabanı, yetki, ekran ve modül dokümanlarını
oluşturmak. Bu dokümanlar sonraki tüm prompt'ların bağlamıdır.

## Bağlam
- Hocanın proje duyurusu
- Kullanıcının proje tanımı (aşağıda)

## Prompt'lar (sırasıyla verildi)

### 1.1 Proje tanımı
```text
Proje, üniversite öğrencilerinin daha kolay staj bulmasını sağlamak için yapılacak bir uygulama olacak.
Şirketler kontenjan açıp, öğrenciler de CV ve kişisel bilgilerini girip bu firmalara başvurabilecekler.
Hocanın verdiği kriterleri karşılayacak şekilde bir tasarım yapacağız ama adım adım yapalım;
bana da "şunu şu amaçla yaptım" diye anlatarak. Proje ile alakalı sorun var mı?
```
**Alınan kararlar:**
- CV PDF yerine form tabanlı tutulacak (Firebase Storage ücretli plan gerektiriyor).
- Roller: admin, career_center, company, student, guest.
- Şirket kaydı kariyer merkezi onayından geçecek.
- Cloud Functions kullanılmayacak (ücretli plan); atomiklik batch/transaction + Security Rules ile sağlanacak.

### 1.2 – 1.6 Ana dokümanlar
Her biri ayrı adımda, önceki dokümanın onayından sonra:
```text
Sonraki adıma geç.
```
| Adım | Üretilen doküman |
|---|---|
| 1.2 | `01-project-overview.md` |
| 1.3 | `02-functional-requirements.md` |
| 1.4 | `04-database-design.md` |
| 1.5 | `06-authentication-authorization.md` |
| 1.6 | `05-ui-ux-guidelines.md` |

### 1.7 Modül dokümanları
```text
Devam.
```
Üretilen: `docs/modules/` altında 12 modül dokümanı + `README.md`.

### 1.8 Prompt dokümanları
```text
Sonraki aşamaya geç.
```
Üretilen: prompt dosyaları. O gün `docs/prompts/` altındaydı; 31 Aralık'ta klasörlere bölünüp proje kökündeki
`prompts/` klasörüne taşındı.

## Kabul Kriterleri
- [x] Her gereksinimin benzersiz kimliği var (FR-*, NFR-*, DB-*, AT-*, T-*)
- [x] ≥ 15 koleksiyon (23), ≥ 15 ekran (28), ≥ 4 rol
- [x] Her ekran bir gereksinime, her koleksiyon bir modüle bağlı
- [x] Yetki hem istemci hem backend (Security Rules) için tanımlı
- [x] Dokümanlar arası tutarlılık kontrol edildi

## Çalıştırma Kaydı

### Çalıştırma #1
- **Tarih:** 2026-12-07 / 2026-12-08
- **Araç / model:** Claude Code (Claude Opus 5.5)
- **Sonuç:** Başarılı
- **Elle yapılan düzeltmeler:** Yok
- **Dokümanda yapılan güncellemeler:**
  - `06` route tablosu, `05`'te ortaya çıkan yeni route'larla eşitlendi.
  - `06` şirket güncelleme kuralına `rejected → pending` (tekrar gönder) geçişi eklendi (`company-management.md` COMP-R6 ile tutarlılık).
  - `06` başvuru oluşturma kuralındaki satır içi `let`, Firestore Rules sözdizimine uygun olarak `postingOpenFor()` fonksiyonuna taşındı.

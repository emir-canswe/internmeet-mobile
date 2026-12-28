# Prompt Dokümanları

Bu klasör, uygulamayı geliştirirken yapay zekâya verilen prompt'ları **çalıştırma sırasıyla** içerir.
Her prompt; hangi dokümanların bağlam olarak verileceğini, görevi, kısıtları, beklenen çıktıyı ve kabul
kriterlerini tanımlar. Çalıştırıldıktan sonra dosyanın sonundaki **Çalıştırma Kaydı** doldurulur.

## Kullanım
1. Aşağıdaki **Ortak Kurallar** bloğunu kopyala.
2. Çalıştırılacak prompt dosyasındaki **Bağlam** bölümünde listelenen dokümanları ekle.
3. **Prompt** bölümünü ekle ve yapay zekâya gönder.
4. Üretilen kodu incele → `flutter analyze` → `flutter test` → kabul kriterlerini tek tek kontrol et.
5. Çalıştırma Kaydı'nı doldur. Kod dokümandan saptıysa ya kodu düzelt ya da önce dokümanı güncelle.

## Ortak Kurallar (her prompt'un başına eklenir)
```text
InternMeet diye bir flutter projesi yapıyoruz, sen de bu projede benimle çalışan flutter geliştiricisisin.
Her seferinde şu kurallara uy:

1. Mimari docs/03-technical-architecture.md'de ne yazıyorsa o. Clean architecture + feature-first, SOLID.
   presentation → domain ← data. domain katmanına flutter ya da firebase import etme.
2. Repository ve use case'ler Future<Result<T>> ya da Stream dönsün, exception dışarı sızmasın.
   Hataları core/errors/failure.dart'taki Failure sınıflarına çevir.
3. Firestore'daki koleksiyon ve alan adlarını docs/04-database-design.md'den birebir al.
   Koleksiyon adlarını sadece core/constants/firestore_collections.dart'tan kullan.
4. Yetkiler docs/06-authentication-authorization.md'ye uysun.
5. Ekranlar docs/05-ui-ux-guidelines.md'ye uysun: core/widgets'taki hazır bileşenleri kullan,
   loading / error / empty durumlarını unutma, renkleri temadan al.
6. State için riverpod, navigasyon için go_router, DI için get_it (core/di/injection.dart) kullanıyoruz.
7. Kullanıcının gördüğü bütün yazılar Türkçe olsun.
8. Kod içindeki açıklama satırlarını Türkçe yaz; hangi gereksinimi yaptığını da belirt (mesela // FR-APP-07).
9. Dokümanda olmayan bir özellik, alan ya da paket ekleme. Emin olmadığın bir şey olursa kafana göre
   yapma, en sonda "Açık Sorular" diye yaz, bana soralım.
10. En sonda oluşturduğun ya da değiştirdiğin her dosyayı tam yolu ve tam içeriğiyle ver,
    altına da kısaca ne yaptığını yaz.
```

## Prompt Listesi ve Durum

| # | Prompt | Modül dokümanı | Durum |
|---|---|---|---|
| 00 | [project-setup.md](00-project-setup.md) | – | ✅ Tamamlandı |
| 01 | [pdd-documentation.md](01-pdd-documentation.md) | – | ✅ Tamamlandı |
| 02 | [firebase-setup.md](02-firebase-setup.md) | – | ✅ Tamamlandı |
| 03 | [core-infrastructure.md](03-core-infrastructure.md) | 03, 05 | ✅ Tamamlandı |
| 04 | [database-implementation.md](04-database-implementation.md) | 04 | 🔶 Script hazır, gerçek projeye yükleme kaldı (ilk admin gerekli) |
| 05 | [security-rules.md](05-security-rules.md) | 06 | ✅ Tamamlandı |
| 06 | [authentication.md](06-authentication.md) | modules/authentication | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 07 | [system-data.md](07-system-data.md) | modules/system-data | 🔶 Kodlandı; gerçek veriyi yüklemek ve telefonda deneme kaldı |
| 08 | [student-cv.md](08-student-cv.md) | modules/student-cv | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 09 | [company.md](09-company.md) | modules/company-management | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 10 | [posting.md](10-posting.md) | modules/internship-posting | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 11 | [application.md](11-application.md) | modules/application | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 12 | [interview.md](12-interview.md) | modules/interview | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 13 | [notification.md](13-notification.md) | modules/notification | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 14 | [dashboard.md](14-dashboard.md) | modules/dashboard | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 15 | [reporting.md](15-reporting.md) | modules/reporting | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 16 | [user-management.md](16-user-management.md) | modules/user-management | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 17 | [role-management.md](17-role-management.md) | modules/role-management | 🔶 Kodlandı; gerçek Firebase ile telefonda deneme kaldı |
| 18 | [testing.md](18-testing.md) | tümü | 🔶 Testler geçti; uçtan uca testlerin telefonda çalıştırılması kaldı |

> Not: Bildirim modülü (13) diğer modüllerin batch'lerinde kullanıldığı için `NotificationWriter.addToBatch`
> ve `NotificationFactory` **03 – core-infrastructure** adımında iskelet olarak oluşturulur; 13. adımda ekranı tamamlanır.
> Aynı şekilde `AuditLogRepository.addToBatch` 03. adımda iskelet olarak oluşturulur.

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

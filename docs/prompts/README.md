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
Sen InternMeet adlı Flutter projesinde çalışan kıdemli bir Flutter geliştiricisisin.
Aşağıdaki kurallara istisnasız uy:

1. Mimari: docs/03-technical-architecture.md – Clean Architecture + feature-first, SOLID.
   Bağımlılık yönü presentation → domain ← data. domain katmanı Flutter ve Firebase import etmez.
2. Repository ve use case'ler Future<Result<T>> veya Stream döner; exception katman dışına sızmaz.
   Hatalar core/errors/failure.dart içindeki Failure sınıflarına çevrilir.
3. Firestore alan ve koleksiyon adları docs/04-database-design.md ile birebir aynıdır.
   Koleksiyon adları yalnızca core/constants/firestore_collections.dart içinden kullanılır.
4. Yetki kuralları docs/06-authentication-authorization.md ile uyumludur.
5. Ekranlar docs/05-ui-ux-guidelines.md'ye uyar: core/widgets bileşenleri kullanılır,
   Loading / Error / Empty durumları ele alınır, renkler Theme üzerinden alınır.
6. State management: flutter_riverpod. Navigasyon: go_router. DI: get_it (core/di/injection.dart).
7. Tüm kullanıcıya görünen metinler Türkçedir.
8. Kodda ilgili gereksinim kimliğini yorum olarak belirt (ör. // FR-APP-07).
9. Dokümanda olmayan özellik, alan veya paket EKLEME. Belirsizlik varsa varsayım yapma,
   soruyu çıktının sonunda "Açık Sorular" başlığı altında listele.
10. Çıktı: oluşturulan/değiştirilen her dosyanın tam yolu ve tam içeriği; ardından kısa açıklama.
```

## Prompt Listesi ve Durum

| # | Prompt | Modül dokümanı | Durum |
|---|---|---|---|
| 00 | [project-setup.md](00-project-setup.md) | – | ✅ Tamamlandı |
| 01 | [pdd-documentation.md](01-pdd-documentation.md) | – | ✅ Tamamlandı |
| 02 | [firebase-setup.md](02-firebase-setup.md) | – | ⏳ Bekliyor |
| 03 | [core-infrastructure.md](03-core-infrastructure.md) | 03, 05 | ⏳ Bekliyor |
| 04 | [database-implementation.md](04-database-implementation.md) | 04 | ⏳ Bekliyor |
| 05 | [security-rules.md](05-security-rules.md) | 06 | ⏳ Bekliyor |
| 06 | [authentication.md](06-authentication.md) | modules/authentication | ⏳ Bekliyor |
| 07 | [system-data.md](07-system-data.md) | modules/system-data | ⏳ Bekliyor |
| 08 | [student-cv.md](08-student-cv.md) | modules/student-cv | ⏳ Bekliyor |
| 09 | [company.md](09-company.md) | modules/company-management | ⏳ Bekliyor |
| 10 | [posting.md](10-posting.md) | modules/internship-posting | ⏳ Bekliyor |
| 11 | [application.md](11-application.md) | modules/application | ⏳ Bekliyor |
| 12 | [interview.md](12-interview.md) | modules/interview | ⏳ Bekliyor |
| 13 | [notification.md](13-notification.md) | modules/notification | ⏳ Bekliyor |
| 14 | [dashboard.md](14-dashboard.md) | modules/dashboard | ⏳ Bekliyor |
| 15 | [reporting.md](15-reporting.md) | modules/reporting | ⏳ Bekliyor |
| 16 | [user-management.md](16-user-management.md) | modules/user-management | ⏳ Bekliyor |
| 17 | [role-management.md](17-role-management.md) | modules/role-management | ⏳ Bekliyor |
| 18 | [testing.md](18-testing.md) | tümü | ⏳ Bekliyor |

> Not: Bildirim modülü (13) diğer modüllerin batch'lerinde kullanıldığı için `NotificationRepository.addToBatch`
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

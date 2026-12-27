# Modül Dokümanları

Her modül dokümanı aynı şablonu izler. Ana dokümanlardaki bilgiyi **tekrar etmez, referans verir**;
modüle özel iş kurallarını, use case'leri ve test senaryolarını ekler.

| # | Modül | Doküman | Feature klasörü | Ekranlar |
|---|---|---|---|---|
| 1 | Kimlik Doğrulama | [authentication.md](authentication.md) | `features/auth` | S01–S04, S24 |
| 2 | Öğrenci CV | [student-cv.md](student-cv.md) | `features/student_cv` | S09, S10 |
| 3 | Şirket Yönetimi | [company-management.md](company-management.md) | `features/company` | S08, S15, S21 |
| 4 | Staj İlanları ve Arama | [internship-posting.md](internship-posting.md) | `features/posting` | S06, S07, S13, S16, S17 |
| 5 | Başvurular | [application.md](application.md) | `features/application` | S11, S12, S18, S19 |
| 6 | Mülakatlar | [interview.md](interview.md) | `features/interview` | S14, S20 |
| 7 | Bildirimler | [notification.md](notification.md) | `features/notification` | S23 |
| 8 | Ana Sayfa | [dashboard.md](dashboard.md) | `features/dashboard` | S05 |
| 9 | Raporlar | [reporting.md](reporting.md) | `features/report` | S22 |
| 10 | Kullanıcı Yönetimi | [user-management.md](user-management.md) | `features/user_management` | S25, S28 |
| 11 | Rol ve Yetki Yönetimi | [role-management.md](role-management.md) | `features/role_management` | S26 |
| 12 | Sabit Veriler | [system-data.md](system-data.md) | `features/system_data` | S27 |

## Kodlama Durumu
Bu klasördeki dokümanlar **planı** anlatır; bir modülün dokümanının olması kodlandığı anlamına gelmez.
27 Aralık 2026 itibarıyla:

| Modül | Durum |
|---|---|
| Kimlik Doğrulama | Bütün ekranları kodlandı, testleri geçti; gerçek Firebase ile henüz denenmedi. Tema seçimi kalıcı değil |
| Bildirimler | Ekranı ve menüdeki rozeti kodlandı, testleri geçti; gerçek Firebase ile henüz denenmedi |
| Kullanıcı Yönetimi | Yalnızca işlem kaydını (audit log) yazan kısım; ekranları yok |
| Sabit Veriler | Seçim alanları ve yönetim ekranı kodlandı, testleri geçti; gerçek veritabanı boş olduğu için henüz gerçek veriyle denenmedi |
| Öğrenci CV | İki ekranı ve şirketin göreceği salt okunur görünüm kodlandı, testleri geçti; gerçek Firebase ile henüz denenmedi |
| Şirket Yönetimi | Üç ekranı kodlandı, testleri geçti; gerçek Firebase ile henüz denenmedi. |
| Staj İlanları ve Arama | Beş ekranı kodlandı, testleri geçti; gerçek Firebase ile henüz denenmedi. |
| Başvurular | Dört ekranı ve "Başvur" butonu kodlandı, testleri geçti; gerçek Firebase ile henüz denenmedi. |
| Mülakatlar | İki ekranı ve başvuru detaylarındaki mülakat bölümü kodlandı, testleri geçti; gerçek Firebase ile henüz denenmedi |
| Ana Sayfa | Dört rolün ana sayfası kodlandı, testleri geçti; gerçek Firebase ile henüz denenmedi |
| Raporlar | Rapor ekranı ve grafikleri kodlandı, testleri geçti; gerçek Firebase ile henüz denenmedi |
| Rol ve Yetki | Henüz başlanmadı |

## Şablon
1. Amaç ve kapsam
2. İlgili gereksinimler (FR / NFR kimlikleri)
3. Veri modelleri ve koleksiyonlar (`04` referansı)
4. Klasör yapısı ve sınıflar (entity, repository, use case, provider)
5. Ekranlar ve davranışlar (`05` referansı)
6. İş kuralları ve backend işlemleri
7. Yetkilendirme (`06` referansı)
8. Validasyon ve hata yönetimi
9. Diğer modüllerle ilişkiler
10. Test senaryoları

## Geliştirme Sırası
Bağımlılıklara göre: **1 → 12 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11**
(Sabit veriler; CV, şirket ve ilan formlarındaki şehir/sektör/üniversite listeleri için erkenden gerekir.)

# 01 - Proje Genel Bakış

> Bu doküman projenin "ne" ve "neden" sorularını cevaplar. Diğer tüm dokümanlar ve
> yapay zekâya verilen prompt'lar bu dokümanı temel alır.

## 1. Proje Adı
**InternMeet** – Üniversite öğrencileri için staj bulma platformu

## 2. Problem
- Öğrenciler staj ilanlarını farklı sitelerde, sosyal medyada ve tanıdık çevresinde dağınık şekilde arıyor.
- Şirketler stajyer ilanlarını öğrencilere ulaştırmakta ve gelen başvuruları düzenli takip etmekte zorlanıyor.
- Başvuru sonrası öğrenci, başvurusunun hangi aşamada olduğunu çoğu zaman öğrenemiyor.
- Üniversite kariyer merkezleri hangi öğrencinin nereye başvurduğunu ve hangi şirketlerin güvenilir olduğunu takip edemiyor.

## 3. Çözüm
Şirketlerin kontenjanlı staj ilanı açtığı, öğrencilerin dijital CV'leri ile bu ilanlara başvurduğu,
başvuru sürecinin uçtan uca takip edildiği ve kariyer merkezinin süreci denetlediği bir mobil uygulama.

## 4. Hedef Kullanıcılar ve Roller

| Rol | Kod | Açıklama |
|---|---|---|
| Admin | `admin` | Sistemin genel yöneticisi. Kullanıcıları, rolleri ve sistem verilerini (sektör, şehir, üniversite) yönetir. |
| Kariyer Merkezi | `career_center` | Şirket kayıtlarını onaylar/reddeder, ilanları denetler, raporları görüntüler. |
| Şirket Yetkilisi | `company` | Şirket profilini yönetir, staj ilanı açar, kontenjan belirler, başvuruları değerlendirir, mülakat planlar. |
| Öğrenci | `student` | Dijital CV'sini oluşturur, ilan arar, kaydeder ve başvurur, başvuru durumunu takip eder. |
| Misafir | `guest` | Giriş yapmadan yalnızca yayındaki ilanları görüntüler; başvuru yapamaz. |

## 5. Kapsam

### Kapsam dahilinde
- E-posta/şifre ile kayıt, giriş, çıkış, şifre sıfırlama (Firebase Authentication)
- Rol bazlı ana sayfa, menü ve ekran erişimi
- Form tabanlı dijital CV: kişisel bilgiler, eğitim, deneyim, yetenek, sertifika, dil
- Şirket kaydı ve kariyer merkezi onayı
- Staj ilanı oluşturma, güncelleme, yayından kaldırma; kontenjan yönetimi
- İlan arama ve filtreleme (şehir, sektör, çalışma şekli, süre)
- İlana başvuru, başvuru durum takibi ve durum geçmişi
- Mülakat planlama
- İlan kaydetme (favoriler)
- Uygulama içi bildirimler
- İstatistik / rapor ekranları
- Firestore Security Rules ile backend tarafında yetkilendirme

### Kapsam dışında
- PDF/dosya olarak CV yükleme (CV form alanlarıyla tutulur; Firebase Storage kullanılmaz)
- Uygulama içi anlık mesajlaşma
- Push bildirim (FCM) – bildirimler uygulama içinde listelenir
- Ödeme, web paneli

## 6. Temel İş Kuralları
1. Kullanıcı kayıt olurken yalnızca `student` veya `company` rolünü seçebilir. `career_center` ve `admin` rolleri yalnızca Admin tarafından atanır.
2. Kullanıcı kendi rol alanını değiştiremez (Security Rules ile engellenir).
3. Şirket, kariyer merkezi onaylamadan ilan yayınlayamaz.
4. Bir ilanın kabul edilen başvuru sayısı kontenjanı aşamaz.
5. Öğrenci aynı ilana yalnızca bir kez başvurabilir.
6. Öğrenci başvuru yapabilmek için CV'sinin zorunlu alanlarını doldurmuş olmalıdır.
7. Son başvuru tarihi geçen ilana başvuru yapılamaz.
8. Başvuru durumu her değiştiğinde durum geçmişine kayıt eklenir ve öğrenciye bildirim gönderilir.
9. Şirket yalnızca kendi ilanlarına gelen başvuruları görebilir.

## 7. Başvuru Yaşam Döngüsü
```
Beklemede ──► İnceleniyor ──► Mülakat ──► Kabul Edildi
     │              │             │
     └──────────────┴─────────────┴────► Reddedildi
Öğrenci, sonuçlanmamış başvurusunu geri çekebilir (Geri Çekildi).
```

## 8. Teknik Özet
| Alan | Seçim |
|---|---|
| Mobil | Flutter, Dart |
| Platform | Android (iOS klasörü var; Firebase ayarı yapılmadı, denenmedi) |
| Backend | Firebase Authentication, Cloud Firestore |
| Mimari | Clean Architecture + feature-first, SOLID (bkz. `03-technical-architecture.md`) |
| Geliştirme yaklaşımı | PDD – Prompt Driven Development |

## 9. Başarı Kriterleri (Hoca gereksinimleri)
- [x] En az 15 Firestore koleksiyonu ve ilişkileri (`04-database-design.md`) – 23 tasarlandı, 22'si kodda kullanılıyor (`app_settings` kullanılmıyor)
- [x] En az 15 ekran (`05-ui-ux-guidelines.md`) – 30 ekran
- [x] Online Firebase entegrasyonu, gerçek CRUD işlemleri – 2 Ocak 2027'de telefonda canlı denendi: ilan, başvuru ve mülakat ekleme, listeleme, durum güncelleme, kayıtlı ilanı silme
- [x] Authentication + backend tarafında Authorization (Security Rules)
- [x] En az 4 rol ve işlem bazlı (CRUD) yetkilendirme
- [x] Android'de çalışan uygulama
- [x] PDD dokümanları (`docs/`) ve prompt kayıtları (`prompts/`)

## 10. Doküman Haritası
| Doküman | İçerik |
|---|---|
| `01-project-overview.md` | Bu doküman |
| `02-functional-requirements.md` | Rol bazlı fonksiyonel gereksinimler |
| `03-technical-architecture.md` | Mimari, klasör yapısı, SOLID, kodlama kuralları |
| `04-database-design.md` | Koleksiyonlar, alanlar, ilişkiler |
| `05-ui-ux-guidelines.md` | Ekranlar, navigasyon, tasarım kuralları |
| `06-authentication-authorization.md` | Roller, yetki matrisi, Security Rules |
| `modules/*.md` | Modül bazlı detaylı gereksinimler |
| `07-test-report.md` | Test sonuçları ve gereksinim–test eşlemesi |
| `../prompts/` | Yapay zekâya verilen prompt'lar ve çalıştırma kayıtları (kurallar, güvenlik, modüller, ekranlar) |

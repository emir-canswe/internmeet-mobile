# 02 - Fonksiyonel Gereksinimler

> Bu doküman sistemin **ne yapması gerektiğini** modül ve rol bazında tanımlar.
> Her gereksinimin benzersiz bir kimliği (ör. `FR-AUTH-01`) vardır. Prompt'larda,
> kodda (yorum satırları) ve testlerde bu kimliklere atıf yapılır; böylece
> gereksinim → prompt → kod → test izlenebilirliği sağlanır.

**Roller:** `admin` · `career_center` · `company` · `student` · `guest` (bkz. `01-project-overview.md`)

**Öncelik:** `Y` = Yüksek (zorunlu, hoca kriteri) · `O` = Orta · `D` = Düşük (zaman kalırsa)

---

## 1. Kimlik Doğrulama (AUTH)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-AUTH-01 | Kullanıcı ad-soyad, e-posta, şifre ve rol (`student` / `company`) seçerek kayıt olabilir. | guest | Y |
| FR-AUTH-02 | Şifre en az 8 karakter, en az 1 harf ve 1 rakam içermelidir. | guest | Y |
| FR-AUTH-03 | Kullanıcı e-posta ve şifre ile giriş yapabilir. | tümü | Y |
| FR-AUTH-04 | Kullanıcı "Şifremi unuttum" ile e-postasına sıfırlama bağlantısı alabilir. | guest | Y |
| FR-AUTH-05 | Oturum uygulama kapatılıp açıldığında korunur; kullanıcı tekrar giriş yapmaz. | tümü | Y |
| FR-AUTH-06 | Kullanıcı çıkış yapabilir; çıkıştan sonra korumalı ekranlara erişemez. | tümü | Y |
| FR-AUTH-07 | Giriş yapmamış kullanıcı yalnızca giriş, kayıt, şifre sıfırlama ve ilan listesi/detay ekranlarını görebilir. | guest | Y |
| FR-AUTH-08 | Admin tarafından pasifleştirilmiş hesap giriş yapamaz; kullanıcıya bilgi mesajı gösterilir. | tümü | O |

## 2. Öğrenci Profili ve Dijital CV (CV)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-CV-01 | Öğrenci kişisel bilgilerini girebilir/güncelleyebilir: telefon, doğum tarihi, şehir, üniversite, bölüm, sınıf, GNO, hakkımda. | student | Y |
| FR-CV-02 | Öğrenci eğitim bilgisi ekleyebilir, düzenleyebilir, silebilir (okul, bölüm, başlangıç-bitiş). | student | Y |
| FR-CV-03 | Öğrenci deneyim (iş/staj/proje) ekleyebilir, düzenleyebilir, silebilir. | student | Y |
| FR-CV-04 | Öğrenci yetenek ekleyebilir ve seviye belirleyebilir (Başlangıç / Orta / İleri). | student | Y |
| FR-CV-05 | Öğrenci sertifika ekleyebilir, düzenleyebilir, silebilir. | student | O |
| FR-CV-06 | Öğrenci yabancı dil ve seviyesini ekleyebilir. | student | O |
| FR-CV-07 | Sistem CV doluluk oranını (%) hesaplar ve profil ekranında gösterir. | student | O |
| FR-CV-08 | Zorunlu CV alanları (kişisel bilgiler + en az 1 eğitim) dolmadan başvuru yapılamaz. | student | Y |
| FR-CV-09 | Şirket, yalnızca kendi ilanına başvurmuş öğrencinin CV'sini görüntüleyebilir. | company | Y |

## 3. Şirket Yönetimi (COMPANY)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-COMP-01 | `company` rolüyle kayıt olan kullanıcı şirket bilgilerini girer: ad, vergi no, sektör, şehir, adres, web sitesi, çalışan sayısı, açıklama. | company | Y |
| FR-COMP-02 | Yeni şirket `pending` (onay bekliyor) durumunda oluşturulur. | company | Y |
| FR-COMP-03 | Şirket yetkilisi şirket profilini güncelleyebilir. | company | Y |
| FR-COMP-04 | Onaylanmamış şirket ilan yayınlayamaz; ana sayfada "Onay bekleniyor" uyarısı görür. | company | Y |
| FR-COMP-05 | Herkes onaylı şirketin herkese açık profilini ve aktif ilanlarını görüntüleyebilir. | tümü | O |

## 4. Staj İlanları (POSTING)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-POST-01 | Onaylı şirket ilan oluşturabilir: başlık, açıklama, sektör, şehir, çalışma şekli (ofis/uzaktan/hibrit), staj türü (zorunlu/gönüllü), süre, kontenjan, son başvuru tarihi, aranan yetenekler. | company | Y |
| FR-POST-02 | Şirket kendi ilanını güncelleyebilir. | company | Y |
| FR-POST-03 | Şirket kendi ilanını yayından kaldırabilir (`closed`) veya silebilir (başvurusu yoksa). | company | Y |
| FR-POST-04 | İlan durumları: `draft` (taslak), `published` (yayında), `closed` (kapalı). | company | Y |
| FR-POST-05 | Kontenjan dolduğunda veya son başvuru tarihi geçtiğinde ilan başvuruya kapanır. | sistem | Y |
| FR-POST-06 | İlan detayında kalan kontenjan ve son başvuru tarihi gösterilir. | tümü | Y |
| FR-POST-07 | Kariyer merkezi uygunsuz ilanı yayından kaldırabilir. | career_center | O |

## 5. Arama ve Filtreleme (SEARCH)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-SRCH-01 | Kullanıcı yayındaki ilanları listeleyebilir (en yeni üstte). | tümü | Y |
| FR-SRCH-02 | İlanlar başlık/şirket adına göre aranabilir. | tümü | Y |
| FR-SRCH-03 | İlanlar şehir, sektör, çalışma şekli ve staj türüne göre filtrelenebilir. | tümü | Y |
| FR-SRCH-04 | Liste sayfalı (sayfa başına 20 ilan) yüklenir. | tümü | O |

## 6. Başvurular (APPLICATION)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-APP-01 | Öğrenci yayındaki bir ilana isteğe bağlı ön yazı ile başvurabilir. | student | Y |
| FR-APP-02 | Öğrenci aynı ilana ikinci kez başvuramaz. | student | Y |
| FR-APP-03 | Öğrenci tüm başvurularını ve güncel durumlarını listeleyebilir. | student | Y |
| FR-APP-04 | Öğrenci sonuçlanmamış başvurusunu geri çekebilir (`withdrawn`). | student | Y |
| FR-APP-05 | Şirket kendi ilanına gelen başvuruları listeleyebilir ve duruma göre filtreleyebilir. | company | Y |
| FR-APP-06 | Şirket başvuru durumunu değiştirebilir: `pending` → `reviewing` → `interview` → `accepted` / `rejected`. | company | Y |
| FR-APP-07 | Kabul edilen başvuru sayısı kontenjanı aşamaz (Firestore transaction ile kontrol). | sistem | Y |
| FR-APP-08 | Her durum değişikliği durum geçmişine kaydedilir (eski durum, yeni durum, değiştiren, tarih, not). | sistem | Y |
| FR-APP-09 | Öğrenci başvuru detayında durum geçmişini zaman çizelgesi olarak görür. | student | O |

## 7. Mülakatlar (INTERVIEW)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-INT-01 | Şirket `interview` durumundaki başvuru için mülakat planlayabilir: tarih-saat, tür (online/yüz yüze), konum veya link, not. | company | Y |
| FR-INT-02 | Şirket mülakatı güncelleyebilir veya iptal edebilir. | company | O |
| FR-INT-03 | Öğrenci kendisine planlanan mülakatları listeleyebilir. | student | Y |
| FR-INT-04 | Mülakat sonrası şirket sonuç ve değerlendirme notu girebilir. | company | D |

## 8. Kayıtlı İlanlar (SAVED)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-SAVE-01 | Öğrenci bir ilanı kaydedebilir / kayıttan çıkarabilir. | student | O |
| FR-SAVE-02 | Öğrenci kaydettiği ilanları listeleyebilir. | student | O |

## 9. Bildirimler (NOTIFICATION)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-NOT-01 | Başvuru durumu değiştiğinde öğrenciye bildirim oluşturulur. | sistem | Y |
| FR-NOT-02 | İlana yeni başvuru geldiğinde şirkete bildirim oluşturulur. | sistem | O |
| FR-NOT-03 | Şirket onaylandığında/reddedildiğinde şirkete bildirim oluşturulur. | sistem | O |
| FR-NOT-04 | Mülakat planlandığında öğrenciye bildirim oluşturulur. | sistem | O |
| FR-NOT-05 | Kullanıcı bildirimlerini listeleyebilir, okundu işaretleyebilir, silebilir. | tümü (giriş yapmış) | Y |
| FR-NOT-06 | Okunmamış bildirim sayısı ana sayfada rozet olarak gösterilir. | tümü (giriş yapmış) | O |

## 10. Kariyer Merkezi (CAREER)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-CAR-01 | Kariyer merkezi onay bekleyen şirketleri listeleyebilir. | career_center | Y |
| FR-CAR-02 | Kariyer merkezi şirketi onaylayabilir veya gerekçe yazarak reddedebilir. | career_center | Y |
| FR-CAR-03 | Kariyer merkezi tüm ilanları ve başvuruları görüntüleyebilir (değiştiremez). | career_center | O |

## 11. Yönetim (ADMIN)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-ADM-01 | Admin tüm kullanıcıları listeleyebilir, role göre filtreleyebilir, arayabilir. | admin | Y |
| FR-ADM-02 | Admin kullanıcının rolünü değiştirebilir (`career_center` ve `admin` atama dahil). | admin | Y |
| FR-ADM-03 | Admin kullanıcıyı pasifleştirebilir / aktifleştirebilir. | admin | Y |
| FR-ADM-04 | Admin rol ve yetki tanımlarını görüntüleyebilir ve güncelleyebilir. | admin | O |
| FR-ADM-05 | Admin sabit verileri yönetebilir: sektör, üniversite ve yetenek ekler, düzenler, pasifleştirir; şehirleri yalnızca görüntüler (SYS-R5). | admin | O |
| FR-ADM-06 | Kritik işlemler (rol değişikliği, pasifleştirme, şirket onayı) işlem kaydına (audit log) yazılır. | sistem | O |
| FR-ADM-07 | Admin işlem kayıtlarını görüntüleyebilir. | admin | D |

## 12. Raporlar ve İstatistik (REPORT)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-REP-01 | Admin ve kariyer merkezi genel istatistikleri görür: toplam öğrenci, şirket, ilan, başvuru, kabul oranı. | admin, career_center | Y |
| FR-REP-02 | Sektöre göre ilan dağılımı ve en çok başvuru alan ilanlar grafikle gösterilir. | admin, career_center | O |
| FR-REP-03 | Şirket kendi ilanlarının istatistiklerini görür: ilan başına başvuru sayısı, durum dağılımı. | company | O |
| FR-REP-04 | Öğrenci kendi başvuru özetini görür: toplam, bekleyen, kabul, red. | student | O |

## 13. Ayarlar (SETTINGS)

| ID | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-SET-01 | Kullanıcı açık/koyu tema seçebilir. | tümü (giriş yapmış) | D |
| FR-SET-02 | Kullanıcı şifresini değiştirebilir (mevcut şifre doğrulanarak). | tümü (giriş yapmış) | O |
| FR-SET-03 | Kullanıcı hesabını silebilir (onay diyaloğu ile). | student, company | D |

---

## 14. Fonksiyonel Olmayan Gereksinimler (NFR)

| ID | Gereksinim |
|---|---|
| NFR-01 | **Güvenlik:** Tüm yetki kontrolleri Firestore Security Rules ile backend tarafında da uygulanır; yalnızca UI gizleme yeterli değildir. |
| NFR-02 | **Online çalışma:** Tüm veriler Cloud Firestore'da tutulur; mock/statik veri kullanılmaz. |
| NFR-03 | **Durum yönetimi:** Her veri ekranı Loading, Error (tekrar dene butonu ile) ve Empty durumlarını gösterir. |
| NFR-04 | **Responsive:** Arayüz 360dp – 600dp+ genişlikte bozulmadan çalışır. |
| NFR-05 | **Performans:** Liste ekranları sayfalı yüklenir; ilk ekran 3 saniye içinde açılır. |
| NFR-06 | **Validasyon:** Tüm formlar istemci tarafında doğrulanır, hata mesajları alan altında Türkçe gösterilir. |
| NFR-07 | **Hata yönetimi:** Firebase hataları kullanıcı dostu Türkçe mesajlara çevrilir (`Failure` sınıfları). |
| NFR-08 | **Mimari:** Kod `03-technical-architecture.md` içindeki Clean Architecture ve SOLID kurallarına uyar. |
| NFR-09 | **Test edilebilirlik:** Use case ve repository'ler birim testlerle test edilir. |
| NFR-10 | **Platform:** Uygulama Android 7.0 (API 24) ve üzeri cihazlarda çalışır. |

---

## 15. Rol – Modül Özet Matrisi

| Modül | admin | career_center | company | student | guest |
|---|---|---|---|---|---|
| Auth | ✔ | ✔ | ✔ | ✔ | Kayıt / giriş |
| Dijital CV | – | Görüntüle | Başvuranı görüntüle | Tam yönetim | – |
| Şirket profili | Görüntüle | Onayla / reddet | Kendi şirketi | Görüntüle | Görüntüle |
| İlanlar | Görüntüle | Görüntüle, kaldır | Kendi ilanları CRUD | Görüntüle | Görüntüle |
| Başvurular | Görüntüle | Görüntüle | Kendi ilanları, durum değiştir | Oluştur, geri çek | – |
| Mülakatlar | – | – | CRUD | Görüntüle | – |
| Kayıtlı ilanlar | – | – | – | CRUD | – |
| Bildirimler | Kendi | Kendi | Kendi | Kendi | – |
| Kullanıcı / rol yönetimi | CRUD | – | – | – | – |
| Sabit veriler | CRUD | – | – | – | – |
| Raporlar | Genel | Genel | Kendi ilanları | Kendi başvuruları | – |

> Detaylı işlem bazlı (Create / Read / Update / Delete) yetki matrisi ve Security Rules
> `06-authentication-authorization.md` dokümanında tanımlanacaktır.

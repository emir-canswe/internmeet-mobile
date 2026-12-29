# 05 - UI / UX Kuralları ve Ekran Tasarımı

> Bu doküman uygulamanın tüm ekranlarını, ekranlar arası navigasyonu ve görsel tasarım kurallarını
> tanımlar. Yapay zekâdan ekran istenirken ilgili ekranın bu dokümandaki tanımı prompt'a eklenir;
> böylece tüm ekranlar aynı görünüm ve davranışa sahip olur.

---

## 1. Tasarım İlkeleri

| İlke | Açıklama |
|---|---|
| Rol odaklı | Kullanıcı yalnızca kendi rolüyle ilgili menü ve aksiyonları görür. |
| En fazla 3 dokunuş | Ana işlemler (ilan bulma → detay → başvuru) en fazla 3 dokunuşla tamamlanır. |
| Durum her zaman görünür | Başvuru durumu, kontenjan, son başvuru tarihi renkli etiketlerle gösterilir. |
| Geri bildirim | Her işlemden sonra kullanıcıya sonuç (SnackBar) gösterilir; uzun işlemlerde buton loading olur. |
| Tutarlılık | Tüm ekranlar `core/widgets` altındaki ortak bileşenleri kullanır; ekran içinde özel stil yazılmaz. |
| Türkçe | Tüm metinler Türkçedir; tarih formatı `dd.MM.yyyy`, saat `HH:mm` (`intl`, `tr_TR`). |

---

## 2. Görsel Dil

### 2.1 Tema
- **Material 3**, **beyaz–mavi** tema (`core/theme/app_theme.dart`): ana renk `#1456D9`, sayfa zemini çok açık
  mavi (`#F4F7FD`), kartlar beyaz ve hafif gölgeli. Koyu temada kartlar gölge yerine ince kenarlıkla ayrılır.
  Uygulama varsayılan olarak **açık temayla** açılır.
- Mavi başlık alanı (giriş ekranları, splash, ana sayfa, Ayarlar'daki profil kartı) `BrandColors`'tan gelir (`core/theme/brand_colors.dart`).
- Uygulama simgesi: mavi zemin üzerinde beyaz mezuniyet kepi (`AppLogo` ile aynı kep). Telefondaki adı **InternMeet**.
- Buton ve form alanı köşe yarıçapı 14 (`AppSpacing.controlRadius`).
- Renkler ekranlarda sabit kodlanmaz; her zaman `Theme.of(context).colorScheme` üzerinden alınır.

### 2.2 Durum Renkleri
| Durum | Renk | Kullanıldığı yer |
|---|---|---|
| `pending` – Beklemede | Gri | Başvuru, şirket onayı |
| `reviewing` – İnceleniyor | Mavi | Başvuru |
| `interview` – Mülakat | Mor | Başvuru |
| `accepted` / `approved` – Kabul / Onaylı | Yeşil | Başvuru, şirket |
| `rejected` – Reddedildi | Kırmızı | Başvuru, şirket |
| `withdrawn` / `closed` – Geri çekildi / Kapalı | Koyu gri | Başvuru, ilan |
| `published` – Yayında | Yeşil | İlan |
| `draft` – Taslak | Turuncu | İlan |
| `scheduled` – Planlandı | Mavi | Mülakat |
| `completed` – Tamamlandı | Yeşil | Mülakat |
| `cancelled` – İptal Edildi | Koyu gri | Mülakat |
| `active` – Aktif | Yeşil | Kullanıcı hesabı (`isActive`) |
| `inactive` – Pasif | Koyu gri | Kullanıcı hesabı (`isActive`) |

Durum → renk/etiket eşlemesi tek yerde tutulur: `core/widgets/status_chip.dart`.

### 2.3 Tipografi ve Boşluk
| Öğe | Değer |
|---|---|
| Yazı tipi | Plus Jakarta Sans (`assets/fonts/`, ücretsiz SIL OFL 1.1 lisansı) |
| Ekran başlığı | `titleLarge` |
| Kart başlığı | `titleMedium` |
| Gövde metni | `bodyMedium` |
| Boşluk ölçeği | 4 – 8 – 12 – 16 – 24 – 32 (`core/constants/app_spacing.dart`) |
| Ekran kenar boşluğu | 16 |
| Kart köşe yarıçapı | 18 (`AppSpacing.cardRadius`) |
| Minimum dokunma alanı | 48 × 48 dp |

---

## 3. Ortak Bileşenler (`lib/core/widgets/`)

| Bileşen | Görevi |
|---|---|
| `AppScaffold` | Rol bazlı alt menü (bottom navigation) + app bar içeren iskelet |
| `LoadingView` | Ortada `CircularProgressIndicator` (listelerde iskelet/shimmer kart) |
| `ErrorView` | İkon + Türkçe hata mesajı + **Tekrar dene** butonu |
| `EmptyView` | İllüstrasyon ikonu + açıklama + opsiyonel aksiyon butonu (ör. "İlanlara göz at") |
| `AsyncValueView<T>` | Riverpod `AsyncValue`'yu otomatik olarak Loading / Error / Empty / Data'ya çevirir |
| `AppTextField` | Etiket, hata mesajı, şifre göster/gizle desteği olan form alanı |
| `AppDateField` | Dokununca Türkçe takvim açan tarih alanı |
| `AppDropdownField<T>` | Az seçenekli açılır liste (ör. sınıf, dil seviyesi) |
| `FormPageLayout` | Tam sayfa form düzeni: doğrulama, altta sabit kaydet butonu, isteğe bağlı ikinci buton ("Taslak kaydet"), "kaydedilmedi" uyarısı |
| `InfoRow` | Etiket–değer satırı |
| `AppButton` | `isLoading` durumunda spinner gösteren, çift tıklamayı engelleyen buton |
| `StatusChip` | Durum etiketi (§2.2) |
| `PostingCard` | İlan kartı: başlık, şirket, şehir, çalışma şekli, kalan kontenjan, son tarih |
| `ConfirmDialog` | Silme, geri çekme, reddetme gibi geri alınamaz işlemler için onay |
| `RoleGate` | Yetki yoksa içeriği gizler (bkz. `06` §5) |
| `SearchFilterBar` | Arama kutusu + filtre butonu (filtreler bottom sheet'te) |
| `ChoiceChipBar<T>` | Yana kaydırılan tek seçimli filtre satırı, ilk seçenek "Tümü" |
| `PagedListView<T>` | Sonsuz kaydırmalı liste; mantığı `core/utils/paged_list_notifier.dart` içinde |
| `AppTag` | İkonlu küçük mavi etiket (ör. şehir, kullanıcı rolü) |
| `AppCard` | Uygulamadaki standart kart: köşe, gölge / kenarlık ve dokunma davranışı |
| `IconBadge` | Açık mavi yuvarlak köşeli kutuda simge |
| `InitialsAvatar` | Kişi ya da şirketin baş harfleri (ör. "Test Yazılım A.Ş." → "TY") |
| `AppSegmentedControl<T>` | Yan yana 2–3 seçenekten birini seçtirir (ör. Öğrenci / Şirket girişi, tema) |
| `HeaderBackdrop` | Mavi başlık alanlarındaki açık daire süsü (giriş, splash, ana sayfa) |
| `AppTabBar` | Seçili sekmesi mavi dolgulu sekme çubuğu |
| `IconHalo` | İç içe iki açık daire içinde simge (boş, hata ve "gönderildi" görünümleri) |
| `StatCard` / `StatGrid` | Ana sayfa ve raporlardaki sayı kartı |
| `AppLogo` | Uygulama logosu (beyaz kare içinde mavi mezuniyet kepi) |
| `FormSheet` | Alttan açılan form düzeni (başlık, hata mesajı, klavye boşluğu); işlem sürerken kapatılamaz |
| `showAppSnackBar` | İşlem sonucu mesajı; hatada kırmızı |

### 3.1 Durum Yönetimi Kuralı (NFR-03)
Veri gösteren **her ekran** dört durumu ele alır:

| Durum | Gösterim |
|---|---|
| Loading | `LoadingView` (ilk yükleme) / liste sonunda küçük spinner (sayfalama) |
| Error | `ErrorView` + Tekrar dene. Ağ hatası ise "İnternet bağlantınızı kontrol edin." |
| Empty | `EmptyView` + ekrana özel mesaj (ör. "Henüz başvurunuz yok.") |
| Data | İçerik; listelerde aşağı çekerek yenileme (pull-to-refresh) |

### 3.2 Form Kuralları (NFR-06)
- Validasyon alan bazında yapılır, hata mesajı alanın altında görünür.
- Gönder butonu form geçersizken pasif değil, basıldığında hataları gösterir.
- Kaydedilmemiş değişiklik varken geri basılırsa "Değişiklikler kaydedilmedi. Çıkılsın mı?" diyaloğu.
- Klavye açıkken form kaydırılabilir; "İleri" tuşu sonraki alana geçer.
- Tam sayfa formlarda kaydet butonu altta sabittir; form uzun olsa da klavye açık olsa da görünür.
- Hata varsa form ilk hatalı alana kendiliğinden kaydırılır.

---

## 4. Responsive Tasarım (NFR-04)

| Genişlik | Düzen |
|---|---|
| < 600 dp (telefon) | Tek sütun liste, alt navigasyon menüsü |
| 600 – 840 dp (küçük tablet / yatay telefon) | İlan ve başvuru listeleri 2 sütunlu grid |
| ≥ 840 dp (tablet) | Sol tarafta `NavigationRail`, liste + detay yan yana |

- Kırılım noktaları `core/constants/breakpoints.dart` içinde tanımlanır; `LayoutBuilder` ile uygulanır.
- Metinler sabit yükseklikli kutulara konmaz; sistem yazı boyutu büyütülünce taşma olmaz.

---

## 5. Navigasyon Yapısı

### 5.1 Rol Bazlı Alt Menü
| Rol | Sekme 1 | Sekme 2 | Sekme 3 | Sekme 4 | Sekme 5 |
|---|---|---|---|---|---|
| student | Ana Sayfa | İlanlar | Başvurular | Bildirimler | Profil (CV) |
| company | Ana Sayfa | İlanlarım | Başvurular | Bildirimler | Şirketim |
| career_center | Ana Sayfa | Şirket Onayları | İlanlar | Raporlar | Bildirimler |
| admin | Ana Sayfa | Kullanıcılar | Şirket Onayları | Raporlar | Yönetim |
| guest | – (yalnızca İlanlar ekranı; app bar'da **Giriş Yap** butonu) | | | | |

Ayarlar ekranına tüm giriş yapmış roller app bar'daki profil ikonundan ulaşır.

### 5.2 Navigasyon Akışı
```mermaid
flowchart TD
    S01[S01 Splash] -->|oturum yok| S06G[S06 İlanlar - misafir]
    S01 -->|oturum var| S05[S05 Ana Sayfa]
    S06G --> S07[S07 İlan Detayı]
    S06G -->|Giriş Yap| S02[S02 Giriş]
    S02 --> S03[S03 Kayıt]
    S02 --> S04[S04 Şifremi Unuttum]
    S02 -->|başarılı| S05
    S03 -->|student| S09[S09 CV Profili]
    S03 -->|company| S15[S15 Şirket Profili]

    S05 -->|student| S06[S06 İlanlar]
    S06 --> S07
    S07 -->|Başvur| S11[S11 Başvurularım]
    S07 --> S08[S08 Şirket Sayfası]
    S11 --> S12[S12 Başvuru Detayı]
    S05 -->|student| S13[S13 Kayıtlı İlanlar]
    S05 -->|student| S14[S14 Mülakatlarım]
    S09 --> S10[S10 CV Bölüm Formu]

    S05 -->|company| S16[S16 İlanlarım]
    S16 --> S17[S17 İlan Oluştur/Düzenle]
    S05 -->|company| S18[S18 Başvurular]
    S18 --> S19[S19 Aday Detayı]
    S19 --> S20[S20 Mülakat Planla]

    S05 -->|career/admin| S21[S21 Şirket Onayları]
    S05 -->|career/admin| S29[S29 Tüm Başvurular]
    S29 --> S30[S30 Başvuru Detayı - salt okunur]
    S30 --> S07
    S05 --> S22[S22 Raporlar]
    S05 -->|admin| S25[S25 Kullanıcı Yönetimi]
    S05 -->|admin| S26[S26 Rol ve Yetkiler]
    S05 -->|admin| S27[S27 Sabit Veriler]
    S05 -->|admin| S28[S28 İşlem Kayıtları]

    S05 --> S23[S23 Bildirimler]
    S05 --> S24[S24 Ayarlar]
    S23 -->|bildirime dokun| S12
```

---

## 6. Ekran Listesi (30 ekran)

| ID | Ekran | Route | Rol | Gereksinim |
|---|---|---|---|---|
| S01 | Splash | `/splash` | tümü | FR-AUTH-05 |
| S02 | Giriş | `/login` | guest | FR-AUTH-03 |
| S03 | Kayıt | `/register` | guest | FR-AUTH-01, 02 |
| S04 | Şifremi Unuttum | `/forgot-password` | guest | FR-AUTH-04 |
| S05 | Ana Sayfa (Dashboard) | `/home` | giriş yapmış | FR-REP-03, 04 |
| S06 | İlan Listesi + Arama/Filtre | `/postings` | tümü | FR-SRCH-01..04 |
| S07 | İlan Detayı | `/postings/:id` | tümü | FR-POST-06, FR-APP-01 |
| S08 | Şirket Sayfası (herkese açık) | `/companies/:id` | tümü | FR-COMP-05 |
| S09 | CV Profili | `/profile/cv` | student | FR-CV-01, 07 |
| S10 | CV Bölüm Formu | `/profile/cv/:section` | student | FR-CV-02..06 |
| S11 | Başvurularım | `/applications/mine` | student | FR-APP-03, 04 |
| S12 | Başvuru Detayı | `/applications/:id` | student | FR-APP-09 |
| S13 | Kayıtlı İlanlar | `/saved` | student | FR-SAVE-01, 02 |
| S14 | Mülakatlarım | `/interviews/mine` | student | FR-INT-03 |
| S15 | Şirket Profili (düzenle) | `/company/profile` | company | FR-COMP-01, 03, 04 |
| S16 | İlanlarım | `/company/postings` | company | FR-POST-02, 03 |
| S17 | İlan Oluştur / Düzenle | `/company/postings/new`, `/company/postings/:id/edit` | company | FR-POST-01, 02 |
| S18 | Gelen Başvurular | `/company/applications` | company | FR-APP-05 |
| S19 | Aday Detayı | `/company/applicants/:applicationId` | company | FR-CV-09, FR-APP-06 |
| S20 | Mülakat Planla / Düzenle | `/company/interviews/new`, `/company/interviews/:id` | company | FR-INT-01, 02, 04 |
| S21 | Şirket Onayları | `/career/company-approvals` | career_center, admin | FR-CAR-01, 02 |
| S22 | Raporlar ve İstatistik | `/reports` | admin, career_center, company, student | FR-REP-01..04 |
| S23 | Bildirimler | `/notifications` | giriş yapmış | FR-NOT-05, 06 |
| S24 | Ayarlar | `/settings` | giriş yapmış | FR-SET-01..03 |
| S25 | Kullanıcı Yönetimi | `/admin/users` | admin | FR-ADM-01..03 |
| S26 | Rol ve Yetki Yönetimi | `/admin/roles` | admin | FR-ADM-04 |
| S27 | Sabit Veri Yönetimi | `/admin/lookups` | admin | FR-ADM-05 |
| S28 | İşlem Kayıtları | `/admin/audit-logs` | admin | FR-ADM-07 |
| S29 | Tüm Başvurular | `/career/applications` | career_center, admin | FR-CAR-03 |
| S30 | Başvuru Detayı (salt okunur) | `/career/applications/:id` | career_center, admin | FR-CAR-03 |

---

## 7. Ekran Detayları

> Her ekran için: içerik, aksiyonlar ve ekrana özel Empty / Error mesajı.
> Loading ve genel Error davranışı §3.1'deki kurala göre tüm ekranlarda aynıdır.

### S01 – Splash
- Logo + uygulama adı. Oturum ve `users` dokümanı kontrol edilir (bkz. `06` §1.3).
- Yönlendirme: oturum yok → S06 (misafir), oturum var → S05.

> **S02–S04 ortak düzeni (`AuthLayout`):** üstte mavi geçişli başlık (logo, uygulama adı, ekran başlığı, açıklama),
> altta üst köşeleri yuvarlak beyaz form alanı. Tablette form en fazla 480 dp genişler. Telefonun geri tuşu S03 ve
> S04'ten S02'ye, S02'den S06'ya döner.

### S02 – Giriş
- Üstte **Öğrenci / Şirket** seçimi. Yalnızca karşılama metnini ve kayıt bağlantısını değiştirir; hangi panelin
  açılacağını hesabın veritabanındaki rolü belirler. Kariyer merkezi ve admin de aynı formdan girer.
- Alanlar: e-posta, şifre (göster/gizle).
- Aksiyonlar: **Giriş Yap**, "Şifremi unuttum" → S04, "Hesabın yok mu? Kayıt ol" (şirkette "Şirketini kaydet") → S03, "Giriş yapmadan ilanlara göz at" → S06.
- Hata: Firebase hata kodları `06` §1.6'daki Türkçe mesajlarla SnackBar'da.

### S03 – Kayıt
- Alanlar: ad soyad, e-posta, şifre, şifre tekrar, rol seçimi (en üstte iki büyük kart: **Öğrenciyim** / **Şirketim**; önceden seçili gelmez, yalnızca şirket girişinden gelene **Şirketim** seçilidir), kişisel veri (KVKK) onay kutusu ve "Verilerim nasıl kullanılıyor?" açıklaması.
- Kayıt sonrası: öğrenci → S09, şirket → S15.

### S04 – Şifremi Unuttum
- Alan: e-posta. Gönderim sonrası aynı ekranda "Sıfırlama bağlantısı e-postanıza gönderildi" bilgisi ve S02'ye dönüş.
- Hesabın var olup olmadığı söylenmez (Firebase de bildirmez); metin "kayıtlı bir hesap varsa" der.

### S05 – Ana Sayfa (rol bazlı içerik)
| Rol | İçerik |
|---|---|
| student | CV doluluk kartı (%; eksikse "CV'ni tamamla" butonu), başvuru özeti (toplam/bekleyen/kabul/red), yaklaşan mülakat, önerilen son ilanlar |
| company | Onay bekliyorsa uyarı banner'ı (FR-COMP-04), aktif ilan sayısı, yeni başvurular, ilan bazlı başvuru sayıları, "Yeni ilan" butonu |
| career_center | Onay bekleyen şirket sayısı (dokununca S21), "Tüm başvurular" (S29), genel istatistik kartları |
| admin | Toplam kullanıcı/şirket/ilan/başvuru kartları, hızlı erişim: S25, S21, S29, S26, S27, S28 |
- Empty (öğrenci, ilan yok): "Şu an yayında ilan bulunmuyor."

### S06 – İlan Listesi + Arama/Filtre
- Üstte `SearchFilterBar`; filtre bottom sheet: şehir, sektör, çalışma şekli, staj türü. Aktif filtreler chip olarak gösterilir, tek dokunuşla kaldırılır.
- `PostingCard` listesi, sonsuz kaydırma ile sayfalama (20'şer).
- Öğrenci kartta kaydet (yer imi) ikonunu görür.
- Empty: "Aramanıza uygun ilan bulunamadı." + **Filtreleri temizle**.

### S07 – İlan Detayı
- Başlık, şirket (dokununca S08), şehir, çalışma şekli, staj türü, süre, açıklama, aranan yetenekler (chip), **kalan kontenjan** ve **son başvuru tarihi** (FR-POST-06).
- Alt sabit buton (öğrenci): **Başvur** → ön yazı bottom sheet'i → onay.
  - Zaten başvurduysa: "Başvuruldu – {durum}" (pasif).
  - CV eksikse: "Başvurmak için CV'ni tamamla" → S09.
  - Kontenjan dolu / süre geçti: "Başvurular kapandı" (pasif).
- Misafir: **Başvurmak için giriş yap** → S02.
- Şirket (kendi ilanı): **Düzenle** → S17, **Başvuruları gör** → S18.
- Kariyer merkezi: **Yayından kaldır** (ConfirmDialog).

### S08 – Şirket Sayfası
- Şirketin baş harfi (logo yükleme kapsam dışı), ad, sektör, şehir, çalışan sayısı, web sitesi, açıklama, şirketin yayındaki ilanları.
- Empty (ilan yok): "Bu şirketin şu an açık ilanı yok."

### S09 – CV Profili
- Üstte doluluk yüzdesi (progress bar) ve eksik zorunlu alan uyarısı.
- Bölüm kartları: Kişisel Bilgiler, Eğitim, Deneyim, Yetenekler, Sertifikalar, Diller. Her kartta kayıtlar listelenir; **Ekle** / düzenle / sil (ConfirmDialog).
- Empty (bölüm boş): "Henüz eğitim bilgisi eklemediniz." + **Ekle**.

### S10 – CV Bölüm Formu
- `:section` parametresine göre form: `personal`, `education`, `experience`, `skill`, `certificate`, `language`.
- Alanlar `04-database-design.md` §3.4–3.9'daki tanımlara birebir uyar; tarih alanları date picker; "Devam ediyor" seçilirse bitiş tarihi gizlenir.

### S11 – Başvurularım
- Durum sekmeleri: Tümü / Devam Eden / Sonuçlanan.
- Kart: ilan başlığı, şirket, başvuru tarihi, `StatusChip`. Dokununca S12.
- Empty: "Henüz başvurunuz yok." + **İlanlara göz at** → S06.

### S12 – Başvuru Detayı
- İlan özeti, ön yazı, durum geçmişi **zaman çizelgesi** (FR-APP-09), varsa mülakat bilgisi.
- Sonuçlanmamışsa **Başvuruyu geri çek** (ConfirmDialog).

### S13 – Kayıtlı İlanlar
- Kaydedilmiş ilan kartları; kaydırarak kaldırma (swipe) + "Geri al" SnackBar.
- Empty: "Kaydettiğiniz ilan yok."

### S14 – Mülakatlarım
- Yaklaşan / geçmiş olarak ayrılmış liste: tarih-saat, şirket, ilan, tür, link veya adres (link dokununca panoya kopyalanır). S11'in üstündeki takvim ikonundan açılır.
- Empty: "Planlanmış mülakatınız yok."

### S15 – Şirket Profili
- Şirket yoksa kayıt formu (**Onaya gönder**); varsa bilgiler + **Bilgileri düzenle**. Alanlar `04` §3.10'a göre. Durum banner'ı: Onay bekliyor (gri) / Onaylı (yeşil) / Reddedildi (kırmızı + gerekçe + **Düzenleyip tekrar gönder**).

### S16 – İlanlarım
- Sekmeler: Yayında / Taslak / Kapalı. Kart: başlık, başvuru sayısı, kontenjan doluluk (`acceptedCount/quota`), son tarih.
- Kart menüsü: Düzenle, Yayına al / Kapat, Sil (yalnızca başvurusu yoksa).
- FAB: **Yeni ilan**. Şirket onaylı değilse taslak hazırlanabilir (POST-R2) ve ekranda açıklama görünür; şirket bilgisi hiç girilmemişse şirket profiline yönlendirilir.
- Empty: "Henüz ilan oluşturmadınız." + **İlk ilanını oluştur**.

### S17 – İlan Oluştur / Düzenle
- Alanlar `04` §3.12'ye göre; yetenekler çoklu seçim (arama destekli).
- Butonlar: **Taslak kaydet**, **Yayınla** (şirket onaylı değilse pasif + açıklama). Yayındaki ilanda yalnızca **Kaydet**.
- Validasyon: son tarih bugünden sonra, kontenjan ≥ 1, kontenjan mevcut kabul sayısından az olamaz.

### S18 – Gelen Başvurular
- Filtre: ilan seçimi (dropdown) + durum chip'leri.
- Kart: öğrenci adı, üniversite, ilan, tarih, `StatusChip`. Dokununca S19.
- Empty: "Bu filtreye uygun başvuru yok."

### S19 – Aday Detayı
- Öğrencinin tam CV'si (salt okunur), ön yazı, durum geçmişi.
- Durum aksiyonları yalnızca geçerli geçişleri gösterir (`06` §3.1): **İncelemeye al**, **Mülakata çağır** (→ S20), **Kabul et**, **Reddet** (gerekçe girişi).
- Kontenjan doluysa **Kabul et** pasif + "Kontenjan dolu" açıklaması.

### S20 – Mülakat Planla / Düzenle
- Alanlar: tarih, saat, süre, tür (online / yüz yüze), link veya adres, not.
- Düzenleme modunda: **İptal et**, mülakat sonrası **Sonuç gir** (olumlu/olumsuz + değerlendirme).

### S21 – Şirket Onayları
- Sekmeler: Bekleyen / Onaylanan / Reddedilen.
- Kart dokununca şirket detay bottom sheet'i: tüm bilgiler + **Onayla** / **Reddet** (gerekçe zorunlu).
- Empty: "Onay bekleyen şirket yok."

### S22 – Raporlar ve İstatistik
| Rol | İçerik |
|---|---|
| admin, career_center | Sayı kartları (öğrenci, şirket, ilan, başvuru, kabul oranı), sektöre göre ilan dağılımı (pasta grafik), en çok başvuru alan 5 ilan (çubuk grafik) |
| company | İlan başına başvuru sayısı (çubuk), başvuru durum dağılımı (pasta) |
| student | Başvuru durum dağılımı (pasta), toplam başvuru / mülakat / kabul sayıları |
- Empty: "Rapor oluşturmak için yeterli veri yok."

### S23 – Bildirimler
- Liste: ikon (türe göre), başlık, metin, göreli zaman ("2 saat önce"); okunmamışlar kalın ve noktalı.
- Dokununca okundu işaretlenir ve `relatedType`'a göre ilgili ekrana gider.
- App bar: **Tümünü okundu işaretle**. Kaydırarak silme.
- Empty: "Bildiriminiz yok."

### S24 – Ayarlar
- Profil bilgisi (ad, e-posta, rol), tema seçimi (sistem / açık / koyu), şifre değiştir, hesabı sil (öğrenci/şirket), uygulama sürümü, **Çıkış yap** (ConfirmDialog).
- Şifre değiştir ve hesabı sil alttan açılan sayfadadır (`FormSheet`); sunucu hatası sayfanın içinde gösterilir.
- Hesap silmede önce mevcut şifre, sonra ConfirmDialog istenir.

### S25 – Kullanıcı Yönetimi
- Arama (e-postanın başına göre) + rol filtresi; kart: ad, e-posta, rol chip'i, aktif/pasif.
- Kart dokununca bottom sheet: **Rol değiştir** (dropdown), **Pasifleştir / Aktifleştir** (ConfirmDialog). Admin kendi rolünü ve aktifliğini değiştiremez; kendi kartında butonlar yerine açıklama görür.

### S26 – Rol ve Yetki Yönetimi
- Rol sekmeleri; seçilen rolün yetkileri modül × işlem tablosunda checkbox olarak. Kutuya dokununca hemen kaydedilir.
- Admin rolünün kullanıcı ve rol düzenleme yetkileri kilitlidir. Sistem rolleri silinemez.

### S27 – Sabit Veri Yönetimi
- Sekmeler: Sektörler / Şehirler / Üniversiteler / Yetenekler. Her sekmede arama + liste; ekle / düzenle (`FormSheet`) ve pasifleştir (ConfirmDialog) / aktifleştir.
- Şehirler salt okunur (SYS-R5). Pasif kayıtlar soluk ve "Pasif" yazısıyla görünür.

### S28 – İşlem Kayıtları
- Kronolojik liste: işlem, yapan, hedef, tarih. İşlem türüne göre filtre. Salt okunur.
- Empty: "Kayıt bulunmuyor."

### S29 – Tüm Başvurular
- Durum chip'leri + liste, en yeni üstte, 50'şer büyür. Kart: öğrenci, üniversite, ilan, şirket, tarih, `StatusChip`. Dokununca S30.
- Empty: "Bu filtreye uygun başvuru yok."

### S30 – Başvuru Detayı (salt okunur)
- S19 ile aynı içerik: CV, ön yazı, durum geçmişi. Karar butonları ve mülakat bölümü yoktur.
- **İlanı gör** → S07 (ilan kapanmış olsa da açılır).

---

## 8. Erişilebilirlik
- Tüm ikon butonlarında `tooltip` / `Semantics` etiketi bulunur.
- Metin ve arka plan kontrastı en az 4.5:1 (Material 3 renk şeması bunu sağlar).
- Durum yalnızca renkle değil, etiket metniyle de belirtilir (renk körlüğü).
- Sistem yazı boyutu %130'a kadar büyütüldüğünde ekranlar taşmadan çalışır.

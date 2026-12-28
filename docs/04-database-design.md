# 04 - Veritabanı Tasarımı (Cloud Firestore)

> Bu doküman tüm koleksiyonları, alanlarını, ilişkilerini ve veri bütünlüğü kurallarını tanımlar.
> `lib/features/*/data/models/` altındaki model sınıfları ve Firestore Security Rules bu dokümana
> birebir uymak zorundadır. Bir alan eklenir/değişirse önce bu doküman güncellenir.

## 1. Genel Kurallar

| Kural | Açıklama |
|---|---|
| Alan adları | `camelCase` (ör. `createdAt`, `companyId`) |
| Koleksiyon adları | `snake_case`, çoğul (ör. `internship_postings`) |
| Kimlikler | Firestore otomatik ID; aksi belirtilmedikçe. `users` ve `student_profiles` doküman ID'si = Firebase Auth `uid` |
| Zaman | `Timestamp`, her zaman `FieldValue.serverTimestamp()` ile yazılır (cihaz saatine güvenilmez) |
| Referanslar | Başka dokümana referans `string` ID olarak tutulur (ör. `companyId`) |
| Denormalizasyon | Listelerde ekstra okuma yapmamak için sık gösterilen alanlar kopyalanır (ör. ilan içinde `companyName`). Kopyalanan alanlar tabloda **(D)** ile işaretlidir. |
| Silme | Kullanıcı ve şirket kayıtları fiziksel silinmez; `isActive` / `status` ile pasifleştirilir (geçmiş başvurular bozulmasın diye). |
| Sabit isimler | Koleksiyon adları kodda yalnızca `lib/core/constants/firestore_collections.dart` içinde tanımlanır. |

> **Neden Cloud Functions yok?** Cloud Functions ücretli (Blaze) plan gerektirir. Bu nedenle sayaç
> güncelleme, durum geçmişi ve bildirim oluşturma işlemleri istemcide **batch / transaction** ile
> atomik yapılır; doğruluğu Security Rules ile backend'de kontrol edilir.

---

## 2. Koleksiyon Listesi (23 koleksiyon)

| # | Koleksiyon | Yol | Modül | Amaç |
|---|---|---|---|---|
| 1 | users | `/users/{uid}` | AUTH, ADMIN | Tüm kullanıcıların hesap ve rol bilgisi |
| 2 | roles | `/roles/{roleId}` | ADMIN | Rol tanımları (merkezi rol yönetimi) |
| 3 | permissions | `/permissions/{permissionId}` | ADMIN | Modül + işlem bazlı yetki tanımları |
| 4 | student_profiles | `/student_profiles/{uid}` | CV | Öğrencinin kişisel bilgileri (CV başlığı) |
| 5 | educations | `/student_profiles/{uid}/educations/{id}` | CV | Eğitim geçmişi |
| 6 | experiences | `/student_profiles/{uid}/experiences/{id}` | CV | İş / staj / proje deneyimi |
| 7 | student_skills | `/student_profiles/{uid}/student_skills/{skillId}` | CV | Öğrencinin yetenekleri ve seviyesi |
| 8 | certificates | `/student_profiles/{uid}/certificates/{id}` | CV | Sertifikalar |
| 9 | student_languages | `/student_profiles/{uid}/student_languages/{id}` | CV | Yabancı diller |
| 10 | companies | `/companies/{companyId}` | COMPANY | Şirket profili ve onay durumu |
| 11 | company_members | `/company_members/{companyId_uid}` | COMPANY | Şirket – kullanıcı bağlantısı |
| 12 | internship_postings | `/internship_postings/{postingId}` | POSTING | Staj ilanları ve kontenjan |
| 13 | applications | `/applications/{postingId_studentId}` | APPLICATION | Başvurular |
| 14 | status_history | `/applications/{appId}/status_history/{id}` | APPLICATION | Başvuru durum değişiklik geçmişi |
| 15 | interviews | `/interviews/{interviewId}` | INTERVIEW | Mülakat planları |
| 16 | saved_postings | `/users/{uid}/saved_postings/{postingId}` | SAVED | Öğrencinin kaydettiği ilanlar |
| 17 | notifications | `/notifications/{notificationId}` | NOTIFICATION | Uygulama içi bildirimler |
| 18 | sectors | `/sectors/{sectorId}` | ADMIN (sabit veri) | Sektör listesi |
| 19 | cities | `/cities/{cityId}` | ADMIN (sabit veri) | Şehir listesi |
| 20 | universities | `/universities/{universityId}` | ADMIN (sabit veri) | Üniversite listesi |
| 21 | skills | `/skills/{skillId}` | ADMIN (sabit veri) | Yetenek kataloğu |
| 22 | audit_logs | `/audit_logs/{logId}` | ADMIN | Kritik işlem kayıtları |
| 23 | app_settings | `/app_settings/{key}` | ADMIN | Sistem ayarları (ör. sayfa boyutu, bakım modu) |

---

## 3. Koleksiyon Detayları

Gösterim: **Z** = zorunlu alan · **(D)** = denormalize kopya · **FK** = başka koleksiyona referans

### 3.1 `users`
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| uid | string | ✔ | Doküman ID ile aynı (Auth uid) |
| email | string | ✔ | Küçük harfe çevrilmiş e-posta |
| fullName | string | ✔ | 2–60 karakter |
| role | string | ✔ | FK → `roles`. `admin` \| `career_center` \| `company` \| `student` |
| isActive | bool | ✔ | `false` ise giriş engellenir (FR-AUTH-08) |
| companyId | string? | | FK → `companies`. Yalnızca `company` rolünde dolu |
| phone | string? | | |
| photoUrl | string? | | |
| createdAt | timestamp | ✔ | |
| updatedAt | timestamp | ✔ | |
| lastLoginAt | timestamp? | | |

### 3.2 `roles`
Doküman ID = rol kodu (`admin`, `career_center`, `company`, `student`).
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| name | string | ✔ | Görünen ad (ör. "Kariyer Merkezi") |
| description | string | ✔ | |
| level | int | ✔ | Yetki seviyesi: admin 100, career_center 50, company 20, student 10 |
| permissionIds | array\<string> | ✔ | FK → `permissions` |
| isSystem | bool | ✔ | `true` ise silinemez |
| updatedAt | timestamp | ✔ | |

### 3.3 `permissions`
Doküman ID = `{modül}.{işlem}` (ör. `posting.create`, `application.update`).
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| module | string | ✔ | `auth`, `cv`, `company`, `posting`, `application`, `interview`, `saved`, `notification`, `user`, `role`, `lookup`, `report`, `audit` |
| action | string | ✔ | `create` \| `read` \| `update` \| `delete` \| `approve` |
| description | string | ✔ | |

### 3.4 `student_profiles`
Doküman ID = öğrencinin `uid`.
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| userId | string | ✔ | FK → `users` |
| fullName | string | ✔ | (D) `users.fullName` |
| phone | string | ✔ | |
| birthDate | timestamp | ✔ | |
| cityId | string | ✔ | FK → `cities` |
| universityId | string | ✔ | FK → `universities` |
| department | string | ✔ | Bölüm |
| grade | int | ✔ | Sınıf: 1–6 (6 = mezun) |
| gpa | double? | | 0.00 – 4.00 |
| about | string? | | En fazla 500 karakter |
| linkedinUrl | string? | | |
| githubUrl | string? | | |
| completionRate | int | ✔ | 0–100, CV doluluk oranı (FR-CV-07) |
| isCvComplete | bool | ✔ | Zorunlu alanlar dolu mu (FR-CV-08) |
| visibleToCompanyIds | array\<string>? | | Başvurulan şirketler; bu şirketler CV'yi okuyabilir (FR-CV-09). İlk başvuruda oluşur; o zamana kadar hiçbir şirket okuyamaz (CV-R6) |
| updatedAt | timestamp | ✔ | |

### 3.5 `educations` (alt koleksiyon)
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| schoolName | string | ✔ | |
| department | string | ✔ | |
| degree | string | ✔ | `high_school` \| `associate` \| `bachelor` \| `master` |
| startDate | timestamp | ✔ | |
| endDate | timestamp? | | Boş = devam ediyor |
| gpa | double? | | |

### 3.6 `experiences` (alt koleksiyon)
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| type | string | ✔ | `job` \| `internship` \| `project` \| `volunteer` |
| title | string | ✔ | Pozisyon / proje adı |
| organization | string | ✔ | Kurum adı |
| description | string? | | |
| startDate | timestamp | ✔ | |
| endDate | timestamp? | | Boş = devam ediyor |

### 3.7 `student_skills` (alt koleksiyon)
Doküman ID = `skillId` (aynı yetenek iki kez eklenemez).
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| skillId | string | ✔ | FK → `skills` |
| skillName | string | ✔ | (D) `skills.name` |
| level | string | ✔ | `beginner` \| `intermediate` \| `advanced` |

### 3.8 `certificates` (alt koleksiyon)
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| name | string | ✔ | |
| issuer | string | ✔ | Veren kurum |
| issueDate | timestamp | ✔ | |
| credentialUrl | string? | | Doğrulama linki |

### 3.9 `student_languages` (alt koleksiyon)
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| language | string | ✔ | ör. "İngilizce" |
| level | string | ✔ | `A1` \| `A2` \| `B1` \| `B2` \| `C1` \| `C2` \| `native` |

### 3.10 `companies`
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| name | string | ✔ | |
| taxNumber | string | ✔ | 10 haneli vergi no |
| sectorId | string | ✔ | FK → `sectors` |
| sectorName | string | ✔ | (D) |
| cityId | string | ✔ | FK → `cities` |
| cityName | string | ✔ | (D) |
| address | string | ✔ | |
| website | string? | | |
| employeeCount | string | ✔ | `1-10` \| `11-50` \| `51-200` \| `201-500` \| `500+` |
| description | string | ✔ | |
| logoUrl | string? | | |
| status | string | ✔ | `pending` \| `approved` \| `rejected` (FR-COMP-02) |
| rejectionReason | string? | | `rejected` ise zorunlu |
| ownerId | string | ✔ | FK → `users` (şirketi kaydeden yetkili) |
| reviewedBy | string? | | FK → `users` (onaylayan kariyer merkezi) |
| reviewedAt | timestamp? | | |
| activePostingCount | int | ✔ | Yayındaki ilan sayısı |
| createdAt | timestamp | ✔ | |
| updatedAt | timestamp | ✔ | |

### 3.11 `company_members`
Doküman ID = `{companyId}_{uid}`.
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| companyId | string | ✔ | FK → `companies` |
| userId | string | ✔ | FK → `users` |
| title | string | ✔ | Unvan (ör. "İK Uzmanı") |
| memberRole | string | ✔ | `owner` \| `recruiter` |
| joinedAt | timestamp | ✔ | |

### 3.12 `internship_postings`
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| companyId | string | ✔ | FK → `companies` |
| companyName | string | ✔ | (D) |
| title | string | ✔ | 5–100 karakter |
| description | string | ✔ | 50–3000 karakter |
| sectorId | string | ✔ | FK → `sectors` |
| sectorName | string | ✔ | (D) |
| cityId | string | ✔ | FK → `cities` |
| cityName | string | ✔ | (D) |
| workMode | string | ✔ | `onsite` \| `remote` \| `hybrid` |
| internshipType | string | ✔ | `mandatory` \| `voluntary` |
| durationWeeks | int | ✔ | 2–52 |
| quota | int | ✔ | Kontenjan, ≥ 1 |
| acceptedCount | int | ✔ | Kabul edilen başvuru sayısı, ≤ `quota` (FR-APP-07) |
| applicationCount | int | ✔ | Toplam başvuru sayısı |
| deadline | timestamp | ✔ | Son başvuru tarihi |
| requiredSkillIds | array\<string> | | FK → `skills` |
| requiredSkillNames | array\<string> | | (D) |
| searchKeywords | array\<string> | ✔ | Başlık + şirket adından üretilen küçük harf kelimeler (FR-SRCH-02) |
| status | string | ✔ | `draft` \| `published` \| `closed` (FR-POST-04) |
| closedReason | string? | | `quota_full` \| `deadline` \| `by_company` \| `by_career_center` |
| createdBy | string | ✔ | FK → `users` |
| createdAt | timestamp | ✔ | |
| updatedAt | timestamp | ✔ | |
| publishedAt | timestamp? | | |

### 3.13 `applications`
Doküman ID = `{postingId}_{studentId}` → aynı ilana ikinci başvuru teknik olarak imkânsızdır (FR-APP-02).
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| postingId | string | ✔ | FK → `internship_postings` |
| postingTitle | string | ✔ | (D) |
| companyId | string | ✔ | FK → `companies` (Security Rules için) |
| companyName | string | ✔ | (D) |
| studentId | string | ✔ | FK → `users` |
| studentName | string | ✔ | (D) |
| studentUniversity | string | ✔ | (D) Şirket listesinde gösterilir |
| coverLetter | string? | | En fazla 1000 karakter |
| status | string | ✔ | `pending` \| `reviewing` \| `interview` \| `accepted` \| `rejected` \| `withdrawn` |
| createdAt | timestamp | ✔ | |
| updatedAt | timestamp | ✔ | |

### 3.14 `status_history` (alt koleksiyon)
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| fromStatus | string? | | İlk kayıtta boş |
| toStatus | string | ✔ | |
| changedBy | string | ✔ | FK → `users` |
| changedByRole | string | ✔ | `student` \| `company` |
| note | string? | | Şirketin açıklaması (ör. red gerekçesi) |
| changedAt | timestamp | ✔ | |

### 3.15 `interviews`
Doküman ID = `{applicationId}_{sıra}` (başvurunun kaçıncı mülakatı olduğu; INT-R5).

| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| applicationId | string | ✔ | FK → `applications` |
| postingId | string | ✔ | FK → `internship_postings` |
| postingTitle | string | ✔ | (D) |
| companyId | string | ✔ | FK → `companies` |
| companyName | string | ✔ | (D) |
| studentId | string | ✔ | FK → `users` |
| studentName | string | ✔ | (D) |
| scheduledAt | timestamp | ✔ | Gelecek bir tarih olmalı |
| durationMinutes | int | ✔ | 15–180 |
| type | string | ✔ | `online` \| `onsite` |
| meetingLink | string? | | `online` ise zorunlu |
| location | string? | | `onsite` ise zorunlu |
| note | string? | | |
| status | string | ✔ | `scheduled` \| `completed` \| `cancelled` |
| result | string? | | `positive` \| `negative` (FR-INT-04) |
| evaluation | string? | | |
| createdBy | string | ✔ | FK → `users` |
| createdAt | timestamp | ✔ | |
| updatedAt | timestamp | ✔ | |

### 3.16 `saved_postings` (alt koleksiyon)
Doküman ID = `postingId` (aynı ilan iki kez kaydedilemez).
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| postingId | string | ✔ | FK → `internship_postings` |
| postingTitle | string | ✔ | (D) |
| companyName | string | ✔ | (D) |
| cityName | string | ✔ | (D) |
| deadline | timestamp | ✔ | (D) |
| savedAt | timestamp | ✔ | |

### 3.17 `notifications`
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| userId | string | ✔ | FK → `users` (alıcı) |
| type | string | ✔ | `application_status` \| `new_application` \| `company_review` \| `interview` \| `system` |
| title | string | ✔ | |
| body | string | ✔ | |
| relatedType | string? | | `application` \| `posting` \| `company` \| `interview` |
| relatedId | string? | | Tıklanınca açılacak kaydın ID'si |
| isRead | bool | ✔ | |
| createdBy | string | ✔ | FK → `users` (bildirimi oluşturan) |
| createdAt | timestamp | ✔ | |

### 3.18 `sectors`
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| name | string | ✔ | ör. "Yazılım", "Finans" |
| isActive | bool | ✔ | |
| order | int | ✔ | Listeleme sırası |

### 3.19 `cities`
Doküman ID = plaka kodu (`"01"` … `"81"`).
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| name | string | ✔ | |
| plateCode | int | ✔ | |

### 3.20 `universities`
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| name | string | ✔ | |
| cityId | string | ✔ | FK → `cities` |
| isActive | bool | ✔ | |

### 3.21 `skills`
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| name | string | ✔ | ör. "Flutter", "SQL" |
| category | string | ✔ | `technical` \| `soft` \| `tool` |
| isActive | bool | ✔ | |

### 3.22 `audit_logs`
Yalnızca oluşturulur; güncellenemez ve silinemez.
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| actorId | string | ✔ | FK → `users` |
| actorRole | string | ✔ | |
| action | string | ✔ | `user.role_changed` \| `user.deactivated` \| `user.activated` \| `company.approved` \| `company.rejected` \| `posting.removed` \| `role.permission_changed` |
| targetType | string | ✔ | `user` \| `company` \| `posting` \| `role` |
| targetId | string | ✔ | |
| details | map | | Ör. `{ "userName": "Ece Su", "oldRole": "student", "newRole": "career_center" }`. Hedefin adı da yazılır (`userName`, `companyName`, `postingTitle`, `roleName`) |
| createdAt | timestamp | ✔ | |

### 3.23 `app_settings`
| Alan | Tip | Z | Açıklama |
|---|---|---|---|
| value | any | ✔ | Ayar değeri |
| description | string | ✔ | |
| updatedBy | string | ✔ | FK → `users` |
| updatedAt | timestamp | ✔ | |

---

## 4. İlişki Diyagramı

```mermaid
erDiagram
    roles ||--o{ users : "rol"
    roles }o--o{ permissions : "permissionIds"
    users ||--o| student_profiles : "1-1 (student)"
    student_profiles ||--o{ educations : ""
    student_profiles ||--o{ experiences : ""
    student_profiles ||--o{ student_skills : ""
    student_profiles ||--o{ certificates : ""
    student_profiles ||--o{ student_languages : ""
    skills ||--o{ student_skills : ""
    users ||--o{ company_members : ""
    companies ||--o{ company_members : ""
    companies ||--o{ internship_postings : ""
    internship_postings ||--o{ applications : ""
    users ||--o{ applications : "student"
    applications ||--o{ status_history : ""
    applications ||--o{ interviews : ""
    users ||--o{ saved_postings : ""
    internship_postings ||--o{ saved_postings : ""
    users ||--o{ notifications : "alıcı"
    sectors ||--o{ companies : ""
    sectors ||--o{ internship_postings : ""
    cities ||--o{ companies : ""
    cities ||--o{ internship_postings : ""
    cities ||--o{ universities : ""
    universities ||--o{ student_profiles : ""
    users ||--o{ audit_logs : "actor"
```

### İlişki Özeti
| İlişki | Tip | Nasıl tutulur |
|---|---|---|
| users → roles | N-1 | `users.role` |
| roles ↔ permissions | N-N | `roles.permissionIds` dizisi |
| users → student_profiles | 1-1 | Aynı doküman ID (`uid`) |
| student_profiles → CV alt koleksiyonları | 1-N | Alt koleksiyon |
| users ↔ companies | N-N | `company_members` ara koleksiyonu (+ hızlı erişim için `users.companyId`) |
| companies → internship_postings | 1-N | `internship_postings.companyId` |
| internship_postings ↔ users (öğrenci) | N-N | `applications` ara koleksiyonu |
| applications → status_history | 1-N | Alt koleksiyon |
| applications → interviews | 1-N | `interviews.applicationId` |
| users ↔ internship_postings (kayıt) | N-N | `users/{uid}/saved_postings` |

---

## 5. Veri Bütünlüğü ve Tutarlılık Kuralları

| # | Kural | Uygulama yöntemi | Gereksinim |
|---|---|---|---|
| DB-01 | Aynı ilana tek başvuru | `applications` doküman ID = `{postingId}_{studentId}`; rules `create` yalnızca doküman yoksa izin verir | FR-APP-02 |
| DB-02 | Kontenjan aşılamaz | Başvuru `accepted` yapılırken **transaction**: ilanı oku → `acceptedCount < quota` ise başvuruyu güncelle + `acceptedCount + 1`. Rules: `acceptedCount <= quota` | FR-APP-07 |
| DB-03 | Başvuru oluşturma atomik | **Batch**: başvuru + ilk `status_history` + `applicationCount + 1` + `visibleToCompanyIds`'e şirket ekleme + şirkete bildirim | FR-APP-01, FR-APP-08 |
| DB-04 | Durum değişikliği atomik | **Batch**: başvuru `status` + `status_history` kaydı + öğrenciye bildirim | FR-APP-08, FR-NOT-01 |
| DB-05 | Geçerli durum geçişi | Rules yalnızca izin verilen geçişleri kabul eder (bkz. `01-project-overview.md` §7); `accepted`, `rejected`, `withdrawn` son durumlardır | FR-APP-06 |
| DB-06 | Rol değiştirilemez | Rules: kullanıcı kendi `users` dokümanında `role`, `isActive`, `companyId` alanlarını değiştiremez (istisna: hesap silerken `isActive: false`, AUTH-R7) | 01 §6.2 |
| DB-07 | Kayıtta rol kısıtı | Rules: `users` oluşturulurken `role` yalnızca `student` veya `company` olabilir | FR-AUTH-01 |
| DB-08 | Onaysız şirket ilan açamaz | Rules: `internship_postings` `published` yazılırken şirketin `status == 'approved'` olması kontrol edilir | FR-COMP-04 |
| DB-09 | Süresi geçen ilana başvuru yok | Rules: `request.time < posting.deadline` ve `posting.status == 'published'` | FR-POST-05 |
| DB-10 | Denormalize alanların güncelliği | Şirket adı değişirse yetkili, şirkete ait ilanlardaki `companyName`'i batch ile günceller. Geçmiş başvurulardaki kopyalar bilinçli olarak değişmez (başvuru anının kaydı). | – |
| DB-11 | Audit log değiştirilemez | Rules: `audit_logs` için `update` ve `delete` her zaman `false` | FR-ADM-06 |
| DB-12 | Sunucu zamanı | `createdAt` / `updatedAt` rules ile `request.time`'a eşit olmak zorunda | – |

---

## 6. Sorgular ve Bileşik İndeksler

| Ekran | Sorgu | Gereken indeks |
|---|---|---|
| İlan listesi | `internship_postings` where `status == published` orderBy `publishedAt desc` | status ASC, publishedAt DESC. Süresi dolanlar okunduktan sonra elenir |
| İlan filtresi | + where `cityId ==` / `sectorId ==` / `workMode ==` | status, cityId, publishedAt DESC (her filtre için benzer). `internshipType` için indeks yok, okunduktan sonra elenir |
| İlan arama | where `searchKeywords array-contains` kelime, `status == published` | searchKeywords, status, publishedAt DESC |
| Şirketin ilanları | where `companyId ==` orderBy `createdAt desc` | companyId ASC, createdAt DESC |
| Şirket sayfasındaki ilanlar | where `status == published`, `companyId ==` | gerekmez (sıralama uygulamada) |
| Başvurularım | `applications` where `studentId ==` orderBy `createdAt desc` | studentId ASC, createdAt DESC |
| İlana gelen başvurular | where `postingId ==` + opsiyonel `status ==` orderBy `createdAt desc` | postingId, status, createdAt DESC |
| Şirketin tüm başvuruları | where `companyId ==` orderBy `createdAt desc` | companyId ASC, createdAt DESC |
| Bildirimlerim | `notifications` where `userId ==` orderBy `createdAt desc` | userId ASC, createdAt DESC |
| Okunmamış sayısı | where `userId ==`, `isRead == false` (count) | userId, isRead |
| Mülakatlarım | `interviews` where `studentId ==` orderBy `scheduledAt` | studentId ASC, scheduledAt ASC |
| Onay bekleyen şirketler | `companies` where `status == pending` orderBy `createdAt` | status ASC, createdAt ASC |
| Kullanıcı yönetimi | `users` + opsiyonel `role ==`, orderBy `createdAt desc` | role ASC, createdAt DESC |
| Kullanıcı arama | `users` where `email` önek aralığı + opsiyonel `role ==`, orderBy `email` | role ASC, email ASC |
| İşlem kayıtları | `audit_logs` + opsiyonel `action ==`, orderBy `createdAt desc` | action ASC, createdAt DESC |

İndeksler `firestore.indexes.json` dosyasında tutulur ve `firebase deploy --only firestore:indexes` ile yüklenir.

---

## 7. Başlangıç Verileri (Seed)
Uygulama ilk kurulumda aşağıdaki verilerle doldurulur:
- `roles`: 4 rol ve `permissionIds`
- `permissions`: tüm modül × işlem kombinasyonları
- `cities`: 81 il
- `sectors`: ~15 sektör (Yazılım, Finans, Sağlık, Üretim, Eğitim, ...)
- `universities`: örnek üniversiteler
- `skills`: ~40 yetenek
- İlk `admin` kullanıcısı (Firebase Console'dan `role: admin` atanarak)
- İsteğe bağlı (`--demo`): demo şirket hesabı, onaylı "Demo Yazılım A.Ş." ve yayında 5 ilan (`tool/seed/demo_data.json`)

# 06 - Kimlik Doğrulama ve Yetkilendirme

> Bu doküman kullanıcının **kim olduğunun** (Authentication) ve **neyi yapabileceğinin**
> (Authorization) nasıl belirlendiğini tanımlar. Yetkilendirme **iki katmanda** uygulanır:
>
> 1. **İstemci (Flutter):** Kullanıcı yetkisi olmayan ekranı, menüyü ve butonu görmez. → Kullanıcı deneyimi içindir.
> 2. **Backend (Firestore Security Rules):** Yetkisiz okuma/yazma isteği sunucuda reddedilir. → **Asıl güvenlik budur.**
>
> İstemci kontrolü atlatılsa bile (ör. değiştirilmiş APK, doğrudan REST isteği) backend kuralları
> veriyi korur. Hiçbir yetki yalnızca istemcide kontrol edilmez (NFR-01).

---

## 1. Authentication

### 1.1 Yöntem
- **Firebase Authentication – E-posta / Şifre**
- Şifreler Firebase tarafından hash'lenerek saklanır; uygulama şifreyi hiçbir yerde tutmaz/loglamaz.
- Oturum token'ı (ID token) Firebase SDK tarafından yönetilir ve otomatik yenilenir (1 saatlik token, refresh token ile).

### 1.2 Kayıt Akışı (FR-AUTH-01, FR-AUTH-02)
```
Kayıt formu (ad, e-posta, şifre, rol: student|company)
   │ istemci validasyonu
   ▼
FirebaseAuth.createUserWithEmailAndPassword
   │ başarılı → uid
   ▼
/users/{uid} oluştur  { role, isActive: true, ... }   ← Rules: role yalnızca student|company
   │
   ├─ role == student → CV oluşturma ekranına yönlendir (/student_profiles/{uid})
   └─ role == company → Şirket bilgileri ekranına yönlendir (/companies, status: pending)
```
- `users` dokümanı oluşturulamazsa (ör. ağ hatası) Auth hesabı silinir ve kullanıcıya hata gösterilir; yarım kayıt kalmaz.

### 1.3 Giriş Akışı (FR-AUTH-03, FR-AUTH-08)
```
E-posta + şifre → signInWithEmailAndPassword
   ▼
/users/{uid} oku
   ├─ doküman yok → çıkış yap, "Kayıt tamamlanmamış" hatası
   ├─ isActive == false → çıkış yap, "Hesabınız pasifleştirilmiş" mesajı
   └─ aktif → lastLoginAt güncelle → rolüne göre ana sayfa
```

### 1.4 Oturum Yönetimi (FR-AUTH-05, FR-AUTH-06)
- Uygulama açılışında Splash ekranı `authStateChanges()` stream'ini dinler.
- Giriş yapmış kullanıcının `/users/{uid}` dokümanı **stream** olarak dinlenir:
  - Admin rolü değiştirirse → menü ve erişimler anında güncellenir.
  - Admin hesabı pasifleştirirse → kullanıcı otomatik çıkış yapar.
- Çıkışta: `FirebaseAuth.signOut()`, Riverpod state temizlenir, `/login`'e yönlendirilir; geri tuşu korumalı ekrana dönemez.

### 1.5 Şifre İşlemleri
| İşlem | Yöntem | Gereksinim |
|---|---|---|
| Şifremi unuttum | `sendPasswordResetEmail` | FR-AUTH-04 |
| Şifre değiştirme | `reauthenticateWithCredential` + `updatePassword` | FR-SET-02 |

### 1.6 Firebase Hata Kodu → Kullanıcı Mesajı (NFR-07)
| Firebase kodu | Mesaj |
|---|---|
| `invalid-credential`, `wrong-password`, `user-not-found` | E-posta veya şifre hatalı. |
| `email-already-in-use` | Bu e-posta adresi zaten kayıtlı. |
| `weak-password` | Şifre en az 8 karakter, harf ve rakam içermelidir. |
| `invalid-email` | Geçerli bir e-posta adresi girin. |
| `too-many-requests` | Çok fazla deneme yapıldı. Lütfen biraz sonra tekrar deneyin. |
| `network-request-failed` | İnternet bağlantınızı kontrol edin. |
| `permission-denied` (Firestore) | Bu işlem için yetkiniz yok. |

---

## 2. Rol Modeli

| Rol | Kod | Seviye | Nasıl atanır |
|---|---|---|---|
| Admin | `admin` | 100 | İlki Firebase Console'dan, sonrakiler Admin tarafından |
| Kariyer Merkezi | `career_center` | 50 | Yalnızca Admin |
| Şirket Yetkilisi | `company` | 20 | Kayıtta seçilir |
| Öğrenci | `student` | 10 | Kayıtta seçilir |
| Misafir | `guest` | 0 | Giriş yapmamış kullanıcı (veritabanında kaydı yok) |

- Kullanıcının rolü **tek kaynak** olarak `/users/{uid}.role` alanında tutulur.
- Rol tanımları ve yetkileri `/roles` ve `/permissions` koleksiyonlarında merkezi olarak tutulur (FR-ADM-04).

---

## 3. İşlem Bazlı Yetki Matrisi (CRUD)

**C** = Create · **R** = Read · **U** = Update · **D** = Delete · **–** = erişim yok

| Koleksiyon | admin | career_center | company | student | guest |
|---|---|---|---|---|---|
| users | R U | R | R* (kendi) U* (kendi, kısıtlı alan) | R* U* (kendi, kısıtlı alan) | C (kayıt) |
| roles / permissions | C R U | R | R | R | – |
| student_profiles + CV alt koleksiyonları | R | R | R** (yalnızca başvuran) | C R U D (kendi) | – |
| companies | R U | R U (yalnızca onay alanları) | C R U (kendi, onay alanları hariç) | R (onaylı) | R (onaylı) |
| company_members | R D | R | C R (kendi şirketi) | – | – |
| internship_postings | R | R U (yalnızca kaldırma) | C R U D (kendi şirketi) | R (yayında) | R (yayında) |
| applications | R | R | R U (kendi ilanları, durum) | C R U (kendi, yalnızca geri çekme) | – |
| status_history | R | R | C R (kendi ilanları) | C R (kendi) | – |
| interviews | R | R | C R U (kendi şirketi) | R U (kendi, yalnızca iptal) | – |
| saved_postings | – | – | – | C R D (kendi) | – |
| notifications | C R U D (kendi) | C R U D (kendi) | C R U D (kendi) | C R U D (kendi) | – |
| sectors / cities / universities / skills | C R U D | R | R | R | R |
| audit_logs | C R | C | – | – | – |
| app_settings | C R U | R | R | R | – |

\* Kendi dokümanında `role`, `isActive`, `companyId`, `email`, `createdAt` alanlarını değiştiremez. Tek istisna: öğrenci
ve şirket hesabını silerken `isActive`'i `false` yapabilir (AUTH-R7), geri açamaz.
\*\* Yalnızca öğrencinin `visibleToCompanyIds` listesinde kendi şirketi varsa.

> Hiçbir rol `users`, `companies`, `applications`, `audit_logs` dokümanlarını fiziksel olarak silemez
> (bkz. `04-database-design.md` §1 – silme yerine pasifleştirme).

### 3.1 Başvuru Durum Geçişleri (DB-05)
| Mevcut durum | company yapabilir | student yapabilir |
|---|---|---|
| `pending` | `reviewing`, `rejected` | `withdrawn` |
| `reviewing` | `interview`, `accepted`, `rejected` | `withdrawn` |
| `interview` | `accepted`, `rejected` | `withdrawn` |
| `accepted` / `rejected` / `withdrawn` | – (son durum) | – (son durum) |

---

## 4. Ekran (Route) Erişim Matrisi

| Route | admin | career_center | company | student | guest |
|---|---|---|---|---|---|
| `/splash`, `/login`, `/register`, `/forgot-password` | | | | | ✔ |
| `/postings`, `/postings/:id`, `/companies/:id` | ✔ | ✔ | ✔ | ✔ | ✔ |
| `/home` (role göre farklı içerik) | ✔ | ✔ | ✔ | ✔ | – |
| `/notifications`, `/settings` | ✔ | ✔ | ✔ | ✔ | – |
| `/profile/cv`, `/profile/cv/:section`, `/applications/mine`, `/applications/:id`, `/saved`, `/interviews/mine` | – | – | – | ✔ | – |
| `/company/profile`, `/company/postings`, `/company/postings/new`, `/company/postings/:id/edit`, `/company/applications`, `/company/applicants/:applicationId`, `/company/interviews/new`, `/company/interviews/:id` | – | – | ✔ | – | – |
| `/career/company-approvals`, `/career/applications`, `/career/applications/:id` | ✔ | ✔ | – | – | – |
| `/reports` | ✔ | ✔ | ✔ (kendi) | ✔ (kendi) | – |
| `/admin/users`, `/admin/roles`, `/admin/lookups`, `/admin/audit-logs` | ✔ | – | – | – | – |

- Giriş yapmış kullanıcı `/login`'e gitmeye çalışırsa `/home`'a yönlendirilir.
- Yukarıdaki role ek olarak sayfanın yetkisi de aranır (ör. `/saved` → `saved.read`; `app_routes.dart` `permissionFor`).
  Admin yetkiyi rolden kaldırınca sayfa kapanır, alt menüdeki sekmesi gizlenir.
- Yetkisiz route'a gidilirse `/home`'a yönlendirilir ve "Bu sayfaya erişim yetkiniz yok" mesajı gösterilir.

---

## 5. İstemci Tarafı Uygulama (Flutter)

| Bileşen | Konum | Görevi |
|---|---|---|
| `AuthRepository` (arayüz) | `features/auth/domain/repositories/` | signIn, signUp, signOut, resetPassword, authStateChanges |
| `FirebaseAuthDataSource` | `features/auth/data/datasources/` | FirebaseAuth + `/users` çağrıları |
| `currentUserProvider` | `features/auth/presentation/providers/` | Giriş yapmış kullanıcının `AppUser` (rol dahil) stream'i |
| `AppRole` enum | `core/constants/app_role.dart` | `admin`, `careerCenter`, `company`, `student`, `guest` |
| `Permission` + `PermissionService` | `core/services/permission_service.dart` | `can(Permission)`: giriş yapanın rolündeki yetkiler (`/roles` koleksiyonundan canlı okunur, okunamazsa kod içi varsayılan) |
| Router guard | `core/router/app_router.dart` | `go_router` `redirect`: §4 matrisine göre yönlendirme |
| `RoleGate` widget | `core/widgets/role_gate.dart` | Yetki yoksa çocuk widget'ı (buton, menü) göstermez |

```dart
// Kullanım örneği
RoleGate(
  permission: Permission.postingCreate,
  child: FloatingActionButton(onPressed: ..., child: Icon(Icons.add)),
)
```

---

## 6. Backend Tarafı Uygulama – Firestore Security Rules

> Aşağıdaki kod, proje kökündeki `firestore.rules` dosyasının aynısıdır. Kurallar Firebase Emulator ile
> test edilir (`test/rules/`), sonra `firebase deploy --only firestore:rules` ile yüklenir.
> İlk taslaktan farklar §6.2'dedir.

```javascript
rules_version = '2';

// InternMeet – Firestore güvenlik kuralları (docs/06-authentication-authorization.md §6).
// Uygulamadaki yetki kontrolleri yalnızca arayüz içindir; asıl denetim burada, sunucuda yapılır.
service cloud.firestore {
  match /databases/{database}/documents {

    // ========== 1. Kimlik ve rol ==========
    function signedIn()    { return request.auth != null; }
    function uid()         { return request.auth.uid; }
    function isSelf(id)    { return signedIn() && uid() == id; }
    function me()          { return get(/databases/$(database)/documents/users/$(uid())).data; }
    function active()      { return signedIn() && me().isActive == true; }          // FR-AUTH-08
    function hasRole(r)    { return active() && me().role == r; }
    function isAdmin()     { return hasRole('admin'); }
    function isStaff()     { return active() && me().role in ['admin', 'career_center']; }
    function isMember(cid) { return hasRole('company') && me().companyId == cid; }

    // ========== 2. Değişiklik ve zaman ==========
    function changedKeys()   { return request.resource.data.diff(resource.data).affectedKeys(); }
    function onlyChanges(ks) { return changedKeys().hasOnly(ks); }
    function keeps(ks)       { return !changedKeys().hasAny(ks); }
    // DB-12: zamanı istemci değil sunucu belirler (FieldValue.serverTimestamp()).
    function createdNow() {
      return request.resource.data.createdAt == request.time
          && request.resource.data.updatedAt == request.time;
    }
    function updatedNow()    { return request.resource.data.updatedAt == request.time; }

    // ========== 3. Başka dokümanlara bakış ==========
    // get(): yazmadan önceki hali, getAfter(): aynı batch tamamlandıktan sonraki hali.
    function company(id)          { return get(/databases/$(database)/documents/companies/$(id)).data; }
    function companyAfter(id)     { return getAfter(/databases/$(database)/documents/companies/$(id)).data; }
    function posting(id)          { return get(/databases/$(database)/documents/internship_postings/$(id)).data; }
    function postingAfter(id)     { return getAfter(/databases/$(database)/documents/internship_postings/$(id)).data; }
    function application(id)      { return get(/databases/$(database)/documents/applications/$(id)).data; }
    function applicationAfter(id) { return getAfter(/databases/$(database)/documents/applications/$(id)).data; }
    function profile(id)          { return get(/databases/$(database)/documents/student_profiles/$(id)).data; }

    // ========== 4. Alan doğrulama (04 §3) ==========
    function textBetween(v, min, max) { return v is string && v.size() >= min && v.size() <= max; }

    function validUser(d) {
      return d.keys().hasAll(['uid', 'email', 'fullName', 'role', 'isActive', 'createdAt', 'updatedAt'])
          && d.email is string
          && textBetween(d.fullName, 2, 60)
          && d.role in ['admin', 'career_center', 'company', 'student']
          && d.isActive is bool;
    }
    function validCompany(d) {
      return d.keys().hasAll(['name', 'taxNumber', 'sectorId', 'sectorName', 'cityId', 'cityName', 'address',
                              'employeeCount', 'description', 'status', 'ownerId', 'activePostingCount',
                              'createdAt', 'updatedAt'])
          && textBetween(d.name, 1, 200)
          && d.taxNumber is string && d.taxNumber.matches('[0-9]{10}')
          && d.sectorId is string && d.cityId is string
          && d.address is string && d.description is string
          && d.employeeCount in ['1-10', '11-50', '51-200', '201-500', '500+']
          && d.status in ['pending', 'approved', 'rejected']
          && d.activePostingCount is int && d.activePostingCount >= 0;
    }
    function validPosting(d) {
      return d.keys().hasAll(['companyId', 'companyName', 'title', 'description', 'sectorId', 'sectorName',
                              'cityId', 'cityName', 'workMode', 'internshipType', 'durationWeeks', 'quota',
                              'acceptedCount', 'applicationCount', 'deadline', 'searchKeywords', 'status',
                              'createdBy', 'createdAt', 'updatedAt'])
          && textBetween(d.title, 5, 100)
          && textBetween(d.description, 50, 3000)
          && d.workMode in ['onsite', 'remote', 'hybrid']
          && d.internshipType in ['mandatory', 'voluntary']
          && d.durationWeeks is int && d.durationWeeks >= 2 && d.durationWeeks <= 52
          && d.quota is int && d.quota >= 1
          && d.deadline is timestamp
          && d.searchKeywords is list
          && d.status in ['draft', 'published', 'closed'];
    }
    function validApplication(d) {
      return d.keys().hasAll(['postingId', 'postingTitle', 'companyId', 'companyName', 'studentId',
                              'studentName', 'studentUniversity', 'status', 'createdAt', 'updatedAt'])
          && d.postingTitle is string && d.companyName is string
          && d.studentName is string && d.studentUniversity is string
          && (d.get('coverLetter', null) == null || textBetween(d.coverLetter, 0, 1000));
    }

    // ========== users ==========
    match /users/{userId} {
      allow read:   if isSelf(userId) || isStaff();
      allow create: if isSelf(userId)
                    && validUser(request.resource.data)
                    && request.resource.data.uid == uid()
                    && request.resource.data.email == request.auth.token.email.lower()
                    && request.resource.data.role in ['student', 'company']           // DB-07
                    && request.resource.data.isActive == true
                    && !('companyId' in request.resource.data)
                    && createdNow();
      allow update: if validUser(request.resource.data)
                    && keeps(['uid', 'email', 'createdAt'])
                    && (updatedNow() || onlyChanges(['lastLoginAt']))                 // AUTH-R4
                    && (isAdmin()
                        || (isSelf(userId) && active()
                            && keeps(['role', 'isActive', 'companyId']))              // DB-06
                        || (isSelf(userId) && active()                                // hesap silme (AUTH-R7)
                            && me().role in ['student', 'company']                    // FR-SET-03
                            && onlyChanges(['isActive', 'updatedAt'])
                            && request.resource.data.isActive == false)
                        || (isSelf(userId) && hasRole('company')                      // şirket kaydında bir kez
                            && onlyChanges(['companyId', 'updatedAt'])
                            && resource.data.get('companyId', null) == null
                            && companyAfter(request.resource.data.companyId).ownerId == uid()));
      allow delete: if false;

      match /saved_postings/{postingId} {
        allow read, create, delete: if isSelf(userId) && hasRole('student');
        allow update: if false;
      }
    }

    // ========== roles / permissions / app_settings (silinemez) ==========
    match /roles/{id} {
      allow read: if signedIn();
      allow create, update: if isAdmin() && updatedNow();
    }
    match /permissions/{id} {
      allow read: if signedIn();
      allow create, update: if isAdmin();
    }
    match /app_settings/{id} {
      allow read: if signedIn();
      allow create, update: if isAdmin() && updatedNow() && request.resource.data.updatedBy == uid();
    }

    // ========== Sabit veriler (misafir de filtrelerde kullanır) ==========
    match /sectors/{id}      { allow read: if true; allow write: if isAdmin(); }
    match /cities/{id}       { allow read: if true; allow write: if isAdmin(); }
    match /universities/{id} { allow read: if true; allow write: if isAdmin(); }
    match /skills/{id}       { allow read: if true; allow write: if isAdmin(); }

    // ========== student_profiles + CV ==========
    function canReadCv(studentId) {
      return isSelf(studentId) || isStaff()
          || (hasRole('company') && me().companyId in profile(studentId).visibleToCompanyIds);   // FR-CV-09
    }
    match /student_profiles/{studentId} {
      allow read:           if canReadCv(studentId);
      allow create, update: if isSelf(studentId) && hasRole('student')
                            && request.resource.data.userId == uid()
                            && updatedNow();
      allow delete:         if false;

      match /{section}/{docId} {
        function isCvSection() {
          return section in ['educations', 'experiences', 'student_skills', 'certificates', 'student_languages'];
        }
        allow read:  if isCvSection() && canReadCv(studentId);
        allow write: if isCvSection() && isSelf(studentId) && hasRole('student');
      }
    }

    // ========== companies ==========
    match /companies/{companyId} {
      allow read:   if resource.data.status == 'approved' || isMember(companyId) || isStaff()
                    || isSelf(resource.data.ownerId);
      allow create: if hasRole('company')
                    && validCompany(request.resource.data)
                    && request.resource.data.ownerId == uid()
                    && request.resource.data.status == 'pending'                      // FR-COMP-02
                    && request.resource.data.activePostingCount == 0
                    && !request.resource.data.keys().hasAny(['reviewedBy', 'reviewedAt', 'rejectionReason'])
                    && me().get('companyId', null) == null                            // COMP-R2
                    && getAfter(/databases/$(database)/documents/users/$(uid())).data.companyId == companyId   // COMP-R1
                    && createdNow();
      allow update: if validCompany(request.resource.data)
                    && keeps(['ownerId', 'createdAt'])
                    && updatedNow()
                    && (companyEditsItself(companyId) || staffReviews() || staffRemovedPosting());
      allow delete: if false;

      // Şirket bilgilerini düzenler; durumu yalnızca rejected → pending yapabilir (COMP-R6).
      function companyEditsItself(cid) {
        return isMember(cid)
            && keeps(['rejectionReason', 'reviewedBy', 'reviewedAt'])
            && (keeps(['status'])
                || (resource.data.status == 'rejected' && request.resource.data.status == 'pending'));
      }
      // Kariyer merkezi onaylar ya da gerekçeyle reddeder (COMP-R4, COMP-R5).
      function staffReviews() {
        return isStaff()
            && onlyChanges(['status', 'rejectionReason', 'reviewedBy', 'reviewedAt', 'updatedAt'])
            && request.resource.data.status in ['approved', 'rejected']
            && request.resource.data.reviewedBy == uid()
            && (request.resource.data.status == 'approved'
                || textBetween(request.resource.data.rejectionReason, 10, 1000));
      }
      // Kariyer merkezi ilan kaldırınca yayındaki ilan sayısı 1 azalır (POST-R3, POST-R10).
      function staffRemovedPosting() {
        return isStaff()
            && onlyChanges(['activePostingCount', 'updatedAt'])
            && request.resource.data.activePostingCount == resource.data.activePostingCount - 1;
      }
    }

    match /company_members/{memberId} {
      allow read:   if isMember(resource.data.companyId) || isStaff();
      allow create: if hasRole('company')
                    && request.resource.data.userId == uid()
                    && memberId == request.resource.data.companyId + '_' + uid()
                    && companyAfter(request.resource.data.companyId).ownerId == uid();
      allow update: if false;
      allow delete: if isAdmin();
    }

    // ========== internship_postings ==========
    match /internship_postings/{postingId} {
      allow read:   if resource.data.status == 'published'
                    || isMember(resource.data.companyId) || isStaff();
      allow create: if isMember(request.resource.data.companyId)
                    && validPosting(request.resource.data)
                    && request.resource.data.createdBy == uid()
                    && request.resource.data.acceptedCount == 0
                    && request.resource.data.applicationCount == 0
                    && createdNow()
                    && (request.resource.data.status == 'draft'
                        || company(request.resource.data.companyId).status == 'approved');   // DB-08
      allow update: if companyEditsPosting() || studentApplies(postingId) || staffCloses();
      allow delete: if isMember(resource.data.companyId) && resource.data.applicationCount == 0;   // FR-POST-03

      function companyEditsPosting() {
        return isMember(resource.data.companyId)
            && validPosting(request.resource.data)
            && keeps(['companyId', 'createdBy', 'createdAt', 'applicationCount'])
            && request.resource.data.acceptedCount
               in [resource.data.acceptedCount, resource.data.acceptedCount + 1]
            && request.resource.data.acceptedCount <= request.resource.data.quota     // DB-02
            && updatedNow()
            && (resource.data.get('closedReason', null) != 'by_career_center'
                || keeps(['status', 'closedReason']))                                  // FR-POST-07
            && (request.resource.data.status != 'published'
                || company(resource.data.companyId).status == 'approved');            // DB-08
      }
      // Sayaç yalnızca aynı batch'te gerçekten yeni bir başvuru oluşuyorsa 1 artar (DB-03).
      function studentApplies(pid) {
        return hasRole('student')
            && onlyChanges(['applicationCount'])
            && request.resource.data.applicationCount == resource.data.applicationCount + 1
            && !exists(/databases/$(database)/documents/applications/$(pid + '_' + uid()))
            && existsAfter(/databases/$(database)/documents/applications/$(pid + '_' + uid()));
      }
      function staffCloses() {                                                        // FR-POST-07
        return isStaff()
            && onlyChanges(['status', 'closedReason', 'updatedAt'])
            && request.resource.data.status == 'closed'
            && request.resource.data.closedReason == 'by_career_center'
            && updatedNow();
      }
    }

    // ========== applications ==========
    match /applications/{appId} {
      allow read:   if isSelf(resource.data.studentId) || isMember(resource.data.companyId) || isStaff();
      allow create: if hasRole('student')
                    && validApplication(request.resource.data)
                    && appId == request.resource.data.postingId + '_' + uid()          // DB-01
                    && request.resource.data.studentId == uid()
                    && request.resource.data.status == 'pending'
                    && createdNow()
                    && profile(uid()).isCvComplete == true                             // FR-CV-08
                    && postingOpenFor(request.resource.data.postingId, request.resource.data.companyId)
                    && postingAfter(request.resource.data.postingId).applicationCount
                       == posting(request.resource.data.postingId).applicationCount + 1;   // DB-03
      allow update: if onlyChanges(['status', 'updatedAt'])
                    && updatedNow()
                    && (studentWithdraws() || companyDecides());
      allow delete: if false;

      function postingOpenFor(pid, cid) {
        let post = posting(pid);
        return post.status == 'published'
            && request.time < post.deadline                                            // DB-09
            && post.acceptedCount < post.quota                                         // POST-R5
            && post.companyId == cid;
      }
      function studentWithdraws() {
        return isSelf(resource.data.studentId) && hasRole('student')
            && request.resource.data.status == 'withdrawn'
            && resource.data.status in ['pending', 'reviewing', 'interview'];
      }
      function validCompanyTransition(from, to) {                                      // DB-05, 06 §3.1
        return (from == 'pending'   && to in ['reviewing', 'rejected'])
            || (from == 'reviewing' && to in ['interview', 'accepted', 'rejected'])
            || (from == 'interview' && to in ['accepted', 'rejected']);
      }
      // Kabul edilirken ilanın acceptedCount'u aynı transaction'da 1 artmalı (DB-02).
      function companyDecides() {
        return isMember(resource.data.companyId)
            && validCompanyTransition(resource.data.status, request.resource.data.status)
            && (request.resource.data.status != 'accepted'
                || postingAfter(resource.data.postingId).acceptedCount
                   == posting(resource.data.postingId).acceptedCount + 1);
      }

      match /status_history/{historyId} {
        allow read:   if isSelf(application(appId).studentId)
                      || isMember(application(appId).companyId) || isStaff();
        allow create: if (isSelf(applicationAfter(appId).studentId)
                          || isMember(applicationAfter(appId).companyId))
                      && request.resource.data.changedBy == uid()
                      && request.resource.data.changedByRole == me().role
                      && request.resource.data.toStatus == applicationAfter(appId).status
                      && request.resource.data.changedAt == request.time;
        allow update, delete: if false;
      }
    }

    // ========== interviews ==========
    match /interviews/{interviewId} {
      allow read:   if isSelf(resource.data.studentId) || isMember(resource.data.companyId) || isStaff();
      allow create: if isMember(request.resource.data.companyId)
                    && matchesApplication(request.resource.data)
                    && validInterview(request.resource.data)                           // FR-INT-01
                    && request.resource.data.status == 'scheduled'
                    && request.resource.data.createdBy == uid()
                    && createdNow();
      allow update: if updatedNow()
                    && (companyUpdates()
                        || (isSelf(resource.data.studentId) && hasRole('student')      // başvuru geri çekilince iptal
                            && onlyChanges(['status', 'updatedAt'])
                            && resource.data.status == 'scheduled'
                            && request.resource.data.status == 'cancelled'
                            && applicationAfter(resource.data.applicationId).status == 'withdrawn'));
      allow delete: if false;   // iptal = status: cancelled

      function matchesApplication(d) {
        let app = application(d.applicationId);
        return app.status == 'interview'                                               // INT-R1
            && app.companyId == d.companyId
            && app.studentId == d.studentId
            && app.postingId == d.postingId;
      }
      function validInterview(d) {                                                     // INT-R2, INT-R3
        return d.durationMinutes is int && d.durationMinutes >= 15 && d.durationMinutes <= 180
            && d.scheduledAt is timestamp && d.scheduledAt > request.time
            && ((d.type == 'online' && d.meetingLink is string && d.meetingLink.matches('https?://.+'))
                || (d.type == 'onsite' && textBetween(d.location, 1, 300)));
      }
      // Sonuçlanmış ya da iptal edilmiş mülakat değiştirilemez.
      function companyUpdates() {
        return isMember(resource.data.companyId)
            && resource.data.status == 'scheduled'
            && ((onlyChanges(['scheduledAt', 'durationMinutes', 'type', 'meetingLink', 'location', 'note', 'updatedAt'])
                 && validInterview(request.resource.data)
                 && application(resource.data.applicationId).status == 'interview')
                || (onlyChanges(['status', 'updatedAt'])
                    && request.resource.data.status == 'cancelled')
                || (onlyChanges(['status', 'result', 'evaluation', 'updatedAt'])       // INT-R6
                    && request.resource.data.status == 'completed'
                    && request.resource.data.result in ['positive', 'negative']
                    && resource.data.scheduledAt <= request.time));
      }
    }

    // ========== notifications ==========
    match /notifications/{notificationId} {
      allow read:   if isSelf(resource.data.userId);
      allow create: if active()
                    && request.resource.data.createdBy == uid()
                    && request.resource.data.isRead == false
                    && request.resource.data.createdAt == request.time;
      allow update: if isSelf(resource.data.userId) && onlyChanges(['isRead']);
      allow delete: if isSelf(resource.data.userId);
    }

    // ========== audit_logs ==========
    match /audit_logs/{logId} {
      allow read:   if isAdmin();
      allow create: if isStaff()
                    && request.resource.data.actorId == uid()
                    && request.resource.data.actorRole == me().role
                    && request.resource.data.createdAt == request.time;
      allow update, delete: if false;                                                  // DB-11
    }
  }
}
```

### 6.1 Kurallarla İlgili Önemli Notlar
- **Sorgular kurala uymalı:** Firestore kuralları filtre değildir. Misafirin ilan listesi sorgusu mutlaka
  `where('status', isEqualTo: 'published')` içermelidir; aksi halde sorgunun tamamı reddedilir.
- **Şirketin başvuru sorgusu:** İlana gelen başvurular listelenirken `where('postingId', ...)` yanında mutlaka
  `where('companyId', isEqualTo: kendi şirketi)` de bulunmalıdır; yoksa sorgu reddedilir.
- **`updatedAt` zorunlu:** Güncellemelerde `updatedAt: FieldValue.serverTimestamp()` gönderilmelidir.
  İstisnalar: `users.lastLoginAt`, öğrencinin `applicationCount` artışı, `notifications.isRead`.
- **`get()` maliyeti:** Her `get()` bir okuma sayılır ve istek başına en fazla 10 `get()` yapılabilir.
  `me()` aynı istekte bir kez okunur (Firestore aynı dokümanı önbellekten verir).
- **`getAfter()`:** Batch içindeki diğer yazmaların sonucunu görmek için kullanılır
  (ör. kabul sırasında ilanın `acceptedCount` değerinin gerçekten 1 arttığını doğrulamak).

### 6.2 İlk Taslaktan Farklar
| # | Fark | Neden |
|---|---|---|
| 1 | `createdAt` / `updatedAt` sunucu saatine eşit olmalı | DB-12 |
| 2 | `validUser`, `validCompany`, `validPosting`, `validApplication` | Eksik ya da yanlış tipte veri yazılmasın |
| 3 | Kayıtta `email`, giriş yapılan hesabın e-postasıyla aynı olmalı | Başkasının e-postasıyla profil açılmasın |
| 4 | Şirket oluştururken `users.companyId` aynı batch'te yazılmalı | COMP-R1, COMP-R2 |
| 5 | Şirket reddinde en az 10 karakter gerekçe zorunlu | COMP-R5 |
| 6 | Kariyer merkezi `activePostingCount` değerini 1 azaltabilir | İlan kaldırma (POST-R3, POST-R10) taslakta engelleniyordu |
| 7 | `applicationCount` yalnızca gerçek bir başvuruyla birlikte artar; şirket bu alanı değiştiremez | Sahte sayaç ve başvurulu ilanın silinmesi engellenir (DB-03, FR-POST-03) |
| 8 | Şirket `acceptedCount` değerini düşüremez | Kontenjan kuralı (DB-02) aşılmasın |
| 9 | Kontenjanı dolu ilana başvurulamaz | POST-R5 |
| 10 | `status_history.toStatus`, başvurunun gerçek durumuyla aynı olmalı | Sahte geçmiş kaydı engellenir |
| 11 | Mülakattaki şirket, öğrenci ve ilan, başvurudakiyle aynı olmalı | Başka şirketin başvurusuna mülakat açılmasın |
| 12 | Öğrenci, başvurusunu geri çekerken kendi mülakatını iptal edebilir | `modules/application.md` §6.4 taslakta engelleniyordu |
| 13 | `roles`, `permissions`, `app_settings` silinemez | §3 matrisi (C R U) |
| 14 | CV alt koleksiyonları yalnızca tanımlı 5 isim olabilir | Tanımsız koleksiyona yazılmasın |

---

## 7. Yetkilendirme Test Senaryoları

Firebase Emulator + `@firebase/rules-unit-testing` ile test edilir. Her satır bir test vakasıdır.

| ID | Senaryo | Beklenen |
|---|---|---|
| AT-01 | Öğrenci kayıtta `role: admin` göndererek `/users` oluşturur | ❌ Reddedilir |
| AT-02 | Öğrenci kendi `users.role` alanını `admin` yapar | ❌ Reddedilir |
| AT-03 | Misafir `status: published` filtresiyle ilan listesi okur | ✅ İzin verilir |
| AT-04 | Misafir filtresiz tüm ilanları okur | ❌ Reddedilir |
| AT-05 | Onaysız şirket `status: published` ilan oluşturur | ❌ Reddedilir |
| AT-06 | Onaylı şirket ilan oluşturur | ✅ İzin verilir |
| AT-07 | Öğrenci aynı ilana ikinci kez başvurur | ❌ Reddedilir |
| AT-08 | Öğrenci CV'si eksikken başvurur | ❌ Reddedilir |
| AT-09 | Öğrenci son başvuru tarihi geçmiş ilana başvurur | ❌ Reddedilir |
| AT-10 | Şirket A, Şirket B'nin ilanına gelen başvuruyu okur | ❌ Reddedilir |
| AT-11 | Şirket kendisine başvurmamış öğrencinin CV'sini okur | ❌ Reddedilir |
| AT-12 | Şirket kontenjanı dolu ilanda başvuruyu `accepted` yapar | ❌ Reddedilir |
| AT-13 | Şirket `pending` başvuruyu doğrudan `accepted` yapar | ❌ Reddedilir (geçersiz geçiş) |
| AT-14 | Öğrenci başvurusunu `accepted` yapar | ❌ Reddedilir |
| AT-15 | Öğrenci `pending` başvurusunu `withdrawn` yapar | ✅ İzin verilir |
| AT-16 | Kullanıcı başkasının bildirimini okur | ❌ Reddedilir |
| AT-17 | Kariyer merkezi şirketi onaylar | ✅ İzin verilir |
| AT-18 | Şirket kendi şirketinin `status` alanını `approved` yapar | ❌ Reddedilir |
| AT-19 | Admin `audit_logs` kaydını siler | ❌ Reddedilir |
| AT-20 | Pasif (`isActive: false`) kullanıcı ilan oluşturur | ❌ Reddedilir |

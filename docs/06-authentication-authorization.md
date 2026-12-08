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
| interviews | R | R | C R U (kendi şirketi) | R (kendi) | – |
| saved_postings | – | – | – | C R D (kendi) | – |
| notifications | C R U D (kendi) | C R U D (kendi) | C R U D (kendi) | C R U D (kendi) | – |
| sectors / cities / universities / skills | C R U D | R | R | R | R |
| audit_logs | C R | C | – | – | – |
| app_settings | C R U | R | R | R | – |

\* Kendi dokümanında `role`, `isActive`, `companyId`, `email`, `createdAt` alanlarını değiştiremez.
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
| `/career/company-approvals` | ✔ | ✔ | – | – | – |
| `/reports` | ✔ | ✔ | ✔ (kendi) | ✔ (kendi) | – |
| `/admin/users`, `/admin/roles`, `/admin/lookups`, `/admin/audit-logs` | ✔ | – | – | – | – |

- Giriş yapmış kullanıcı `/login`'e gitmeye çalışırsa `/home`'a yönlendirilir.
- Yetkisiz route'a gidilirse `/home`'a yönlendirilir ve "Bu sayfaya erişim yetkiniz yok" mesajı gösterilir.

---

## 5. İstemci Tarafı Uygulama (Flutter)

| Bileşen | Konum | Görevi |
|---|---|---|
| `AuthRepository` (arayüz) | `features/auth/domain/repositories/` | signIn, signUp, signOut, resetPassword, authStateChanges |
| `FirebaseAuthDataSource` | `features/auth/data/datasources/` | FirebaseAuth + `/users` çağrıları |
| `currentUserProvider` | `features/auth/presentation/providers/` | Giriş yapmış kullanıcının `AppUser` (rol dahil) stream'i |
| `AppRole` enum | `core/constants/app_role.dart` | `admin`, `careerCenter`, `company`, `student`, `guest` |
| `Permission` + `PermissionService` | `core/services/permission_service.dart` | `can(AppRole, Permission)`: rol-yetki eşlemesi (`/roles` koleksiyonundan yüklenir) |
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

## 6. Backend Tarafı Uygulama – Firestore Security Rules (Taslak)

> Bu taslak `firestore.rules` dosyasının temelidir. Kurallar Firebase Emulator ile test edildikten
> sonra `firebase deploy --only firestore:rules` ile yüklenir.

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // ---------- Yardımcı fonksiyonlar ----------
    function signedIn()      { return request.auth != null; }
    function uid()           { return request.auth.uid; }
    function me()            { return get(/databases/$(database)/documents/users/$(uid())).data; }
    function active()        { return signedIn() && me().isActive == true; }
    function hasRole(r)      { return active() && me().role == r; }
    function isAdmin()       { return hasRole('admin'); }
    function isCareer()      { return hasRole('career_center'); }
    function isStaff()       { return isAdmin() || isCareer(); }
    function isMember(cid)   { return hasRole('company') && me().companyId == cid; }
    function changedKeys()   { return request.resource.data.diff(resource.data).affectedKeys(); }
    function onlyChanges(ks) { return changedKeys().hasOnly(ks); }
    function companyApproved(cid) {
      return get(/databases/$(database)/documents/companies/$(cid)).data.status == 'approved';
    }

    // ---------- users ----------
    match /users/{userId} {
      allow read:   if (signedIn() && uid() == userId) || isStaff();
      allow create: if signedIn() && uid() == userId
                    && request.resource.data.role in ['student', 'company']      // DB-07
                    && request.resource.data.isActive == true
                    && !('companyId' in request.resource.data);
      allow update: if isAdmin()
                    || (uid() == userId && active()
                        && !changedKeys().hasAny(['role', 'isActive', 'companyId', 'email', 'createdAt']))   // DB-06
                    || (uid() == userId && hasRole('company')                    // şirket kaydında bir kez
                        && onlyChanges(['companyId', 'updatedAt'])
                        && resource.data.get('companyId', null) == null
                        && getAfter(/databases/$(database)/documents/companies/$(request.resource.data.companyId)).data.ownerId == uid());
      allow delete: if false;

      match /saved_postings/{postingId} {
        allow read, create, delete: if uid() == userId && hasRole('student');
        allow update: if false;
      }
    }

    // ---------- roles / permissions / app_settings ----------
    match /roles/{id}        { allow read: if signedIn(); allow write: if isAdmin(); }
    match /permissions/{id}  { allow read: if signedIn(); allow write: if isAdmin(); }
    match /app_settings/{id} { allow read: if signedIn(); allow write: if isAdmin(); }

    // ---------- sabit veriler (misafir filtrelerde kullanır) ----------
    match /sectors/{id}      { allow read: if true; allow write: if isAdmin(); }
    match /cities/{id}       { allow read: if true; allow write: if isAdmin(); }
    match /universities/{id} { allow read: if true; allow write: if isAdmin(); }
    match /skills/{id}       { allow read: if true; allow write: if isAdmin(); }

    // ---------- student_profiles + CV ----------
    function canReadCv(studentId) {
      let p = get(/databases/$(database)/documents/student_profiles/$(studentId)).data;
      return uid() == studentId || isStaff()
          || (hasRole('company') && me().companyId in p.visibleToCompanyIds);     // FR-CV-09
    }
    match /student_profiles/{studentId} {
      allow read:           if signedIn() && canReadCv(studentId);
      allow create, update: if uid() == studentId && hasRole('student');
      allow delete:         if false;

      match /{section}/{docId} {   // educations, experiences, student_skills, certificates, student_languages
        allow read:  if signedIn() && canReadCv(studentId);
        allow write: if uid() == studentId && hasRole('student');
      }
    }

    // ---------- companies ----------
    match /companies/{companyId} {
      allow read:   if resource.data.status == 'approved' || isMember(companyId) || isStaff()
                    || (signedIn() && resource.data.ownerId == uid());
      allow create: if hasRole('company')
                    && request.resource.data.ownerId == uid()
                    && request.resource.data.status == 'pending'                  // FR-COMP-02
                    && me().get('companyId', null) == null;
      allow update: if (isMember(companyId)
                        && !changedKeys().hasAny(['rejectionReason', 'reviewedBy', 'reviewedAt', 'ownerId'])
                        && (!changedKeys().hasAny(['status'])                          // yalnızca rejected → pending (tekrar gönder)
                            || (resource.data.status == 'rejected' && request.resource.data.status == 'pending')))
                    || (isStaff()
                        && onlyChanges(['status', 'rejectionReason', 'reviewedBy', 'reviewedAt', 'updatedAt'])
                        && request.resource.data.status in ['approved', 'rejected']
                        && request.resource.data.reviewedBy == uid());
      allow delete: if false;
    }

    match /company_members/{memberId} {
      allow read:   if isMember(resource.data.companyId) || isStaff();
      allow create: if hasRole('company')
                    && request.resource.data.userId == uid()
                    && memberId == request.resource.data.companyId + '_' + uid()
                    && getAfter(/databases/$(database)/documents/companies/$(request.resource.data.companyId)).data.ownerId == uid();
      allow update: if false;
      allow delete: if isAdmin();
    }

    // ---------- internship_postings ----------
    match /internship_postings/{postingId} {
      allow read:   if resource.data.status == 'published'
                    || isMember(resource.data.companyId) || isStaff();
      allow create: if isMember(request.resource.data.companyId)
                    && request.resource.data.acceptedCount == 0
                    && request.resource.data.applicationCount == 0
                    && request.resource.data.quota >= 1
                    && (request.resource.data.status == 'draft'
                        || companyApproved(request.resource.data.companyId));          // DB-08
      allow update: if (isMember(resource.data.companyId)
                        && !changedKeys().hasAny(['companyId', 'createdBy', 'createdAt'])
                        && request.resource.data.acceptedCount <= request.resource.data.quota   // DB-02
                        && (request.resource.data.status != 'published' || companyApproved(resource.data.companyId)))
                    || (hasRole('student')                                             // başvuruda sayaç +1
                        && onlyChanges(['applicationCount'])
                        && request.resource.data.applicationCount == resource.data.applicationCount + 1)
                    || (isStaff()                                                      // FR-POST-07
                        && onlyChanges(['status', 'closedReason', 'updatedAt'])
                        && request.resource.data.status == 'closed'
                        && request.resource.data.closedReason == 'by_career_center');
      allow delete: if isMember(resource.data.companyId) && resource.data.applicationCount == 0;   // FR-POST-03
    }

    // ---------- applications ----------
    function validCompanyTransition(from, to) {
      return (from == 'pending'   && to in ['reviewing', 'rejected'])
          || (from == 'reviewing' && to in ['interview', 'accepted', 'rejected'])
          || (from == 'interview' && to in ['accepted', 'rejected']);
    }
    function postingOpenFor(postingId, companyId) {
      let post = get(/databases/$(database)/documents/internship_postings/$(postingId)).data;
      return post.status == 'published'
          && request.time < post.deadline                                              // DB-09
          && post.companyId == companyId;
    }
    match /applications/{appId} {
      allow read:   if (signedIn() && resource.data.studentId == uid())
                    || isMember(resource.data.companyId) || isStaff();
      allow create: if hasRole('student')
                    && appId == request.resource.data.postingId + '_' + uid()          // DB-01
                    && request.resource.data.studentId == uid()
                    && request.resource.data.status == 'pending'
                    && get(/databases/$(database)/documents/student_profiles/$(uid())).data.isCvComplete == true   // FR-CV-08
                    && postingOpenFor(request.resource.data.postingId, request.resource.data.companyId);
      allow update: if (resource.data.studentId == uid() && hasRole('student')        // geri çekme
                        && onlyChanges(['status', 'updatedAt'])
                        && request.resource.data.status == 'withdrawn'
                        && resource.data.status in ['pending', 'reviewing', 'interview'])
                    || (isMember(resource.data.companyId)                              // DB-05
                        && onlyChanges(['status', 'updatedAt'])
                        && validCompanyTransition(resource.data.status, request.resource.data.status)
                        && (request.resource.data.status != 'accepted'                 // DB-02: kabul = sayaç +1
                            || getAfter(/databases/$(database)/documents/internship_postings/$(resource.data.postingId)).data.acceptedCount
                               == get(/databases/$(database)/documents/internship_postings/$(resource.data.postingId)).data.acceptedCount + 1));
      allow delete: if false;

      match /status_history/{historyId} {
        function app() { return get(/databases/$(database)/documents/applications/$(appId)).data; }
        allow read:   if (signedIn() && app().studentId == uid()) || isMember(app().companyId) || isStaff();
        allow create: if request.resource.data.changedBy == uid()
                      && ((hasRole('student') && appId.matches('.*_' + uid()))
                          || isMember(getAfter(/databases/$(database)/documents/applications/$(appId)).data.companyId));
        allow update, delete: if false;
      }
    }

    // ---------- interviews ----------
    match /interviews/{interviewId} {
      allow read:   if (signedIn() && resource.data.studentId == uid())
                    || isMember(resource.data.companyId) || isStaff();
      allow create: if isMember(request.resource.data.companyId)
                    && get(/databases/$(database)/documents/applications/$(request.resource.data.applicationId)).data.status == 'interview'
                    && request.resource.data.scheduledAt > request.time;               // FR-INT-01
      allow update: if isMember(resource.data.companyId)
                    && !changedKeys().hasAny(['companyId', 'studentId', 'applicationId']);
      allow delete: if false;   // iptal = status: cancelled
    }

    // ---------- notifications ----------
    match /notifications/{notificationId} {
      allow read:   if signedIn() && resource.data.userId == uid();
      allow create: if active()
                    && request.resource.data.createdBy == uid()
                    && request.resource.data.isRead == false;
      allow update: if signedIn() && resource.data.userId == uid() && onlyChanges(['isRead']);
      allow delete: if signedIn() && resource.data.userId == uid();
    }

    // ---------- audit_logs ----------
    match /audit_logs/{logId} {
      allow read:   if isAdmin();
      allow create: if isStaff() && request.resource.data.actorId == uid();
      allow update, delete: if false;                                                  // DB-11
    }
  }
}
```

### 6.1 Kurallarla İlgili Önemli Notlar
- **Sorgular kurala uymalı:** Firestore kuralları filtre değildir. Misafirin ilan listesi sorgusu mutlaka
  `where('status', isEqualTo: 'published')` içermelidir; aksi halde sorgunun tamamı reddedilir.
- **`get()` maliyeti:** Her `get()` bir okuma sayılır ve istek başına en fazla 10 `get()` yapılabilir.
  `me()` aynı istekte bir kez okunur (Firestore aynı dokümanı önbellekten verir).
- **`getAfter()`:** Batch içindeki diğer yazmaların sonucunu görmek için kullanılır
  (ör. kabul sırasında ilanın `acceptedCount` değerinin gerçekten 1 arttığını doğrulamak).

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

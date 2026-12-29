// Firestore güvenlik kuralı testleri – docs/06-authentication-authorization.md §7.
// Çalıştırma: bkz. README.md
//
// Her testten önce veritabanı temizlenir ve aynı başlangıç verisi (seed) kurallar kapalıyken yazılır.
// Sonra test, belirli bir kullanıcı gibi davranıp işlemin kabul / ret edildiğini kontrol eder.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {
  initializeTestEnvironment, assertFails, assertSucceeds,
} = require('@firebase/rules-unit-testing');
const {
  doc, getDoc, getCountFromServer, getDocs, setDoc, updateDoc, deleteDoc, collection, query, where, orderBy, limit,
  writeBatch, serverTimestamp, increment, arrayUnion, Timestamp,
} = require('firebase/firestore');

const DAY = 24 * 60 * 60 * 1000;
const fromNow = (days) => Timestamp.fromMillis(Date.now() + days * DAY);
const past = fromNow(-30);

let env;

// ---------- Kullanıcılar ----------
const as = (uid) => env.authenticatedContext(uid, { email: `${uid}@test.com` }).firestore();
const guest = () => env.unauthenticatedContext().firestore();
/** Kuralları devre dışı bırakarak hazırlık verisi yazar. */
const admin = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));
const patch = (docPath, data) => admin((db) => updateDoc(doc(db, docPath), data));

// ---------- Örnek veriler ----------
const user = (uid, role, extra = {}) => ({
  uid, email: `${uid}@test.com`, fullName: `Test ${uid}`, role, isActive: true,
  createdAt: past, updatedAt: past, ...extra,
});
const company = (ownerId, status, extra = {}) => ({
  name: 'Test A.Ş.', taxNumber: '1234567890', sectorId: 'sec_software', sectorName: 'Yazılım',
  cityId: '06', cityName: 'Ankara', address: 'Çankaya', employeeCount: '11-50',
  description: 'Test şirketi', status, ownerId, activePostingCount: 0,
  createdAt: past, updatedAt: past, ...extra,
});
const posting = (companyId, status, extra = {}) => ({
  companyId, companyName: 'Test A.Ş.', title: 'Mobil Stajyer', description: 'x'.repeat(60),
  sectorId: 'sec_software', sectorName: 'Yazılım', cityId: '06', cityName: 'Ankara',
  workMode: 'onsite', internshipType: 'mandatory', durationWeeks: 8, quota: 2,
  acceptedCount: 0, applicationCount: 0, deadline: fromNow(10), searchKeywords: ['mobil'],
  status, createdBy: 'ownerA', createdAt: past, updatedAt: past, ...extra,
});
const application = (postingId, companyId, studentId, status, extra = {}) => ({
  postingId, postingTitle: 'Mobil Stajyer', companyId, companyName: 'Test A.Ş.',
  studentId, studentName: 'Test Öğrenci', studentUniversity: 'Test Üniversitesi',
  status, createdAt: past, updatedAt: past, ...extra,
});
const profile = (uid, extra = {}) => ({
  userId: uid, fullName: `Test ${uid}`, phone: '5550000000', birthDate: past, cityId: '06',
  universityId: 'uni_test', department: 'Bilgisayar Mühendisliği', grade: 3,
  completionRate: 80, isCvComplete: true, visibleToCompanyIds: [], updatedAt: past, ...extra,
});
const notification = (userId, createdBy, extra = {}) => ({
  userId, type: 'system', title: 'Başlık', body: 'Metin', isRead: false,
  createdBy, createdAt: past, ...extra,
});
const now = () => ({ createdAt: serverTimestamp(), updatedAt: serverTimestamp() });

async function seed(db) {
  const b = writeBatch(db);
  const put = (p, d) => b.set(doc(db, p), d);
  put('users/admin1', user('admin1', 'admin'));
  put('users/career1', user('career1', 'career_center'));
  put('users/ownerA', user('ownerA', 'company', { companyId: 'compA' }));
  put('users/ownerB', user('ownerB', 'company', { companyId: 'compB' }));
  put('users/ownerP', user('ownerP', 'company', { companyId: 'compP' }));
  put('users/newOwner', user('newOwner', 'company'));
  put('users/passive', user('passive', 'company', { companyId: 'compA', isActive: false }));
  put('users/stu1', user('stu1', 'student'));
  put('users/stu2', user('stu2', 'student'));

  put('companies/compA', company('ownerA', 'approved', { activePostingCount: 1 }));
  put('companies/compB', company('ownerB', 'approved'));
  put('companies/compP', company('ownerP', 'pending'));

  put('student_profiles/stu1', profile('stu1'));
  put('student_profiles/stu2', profile('stu2', { visibleToCompanyIds: ['compB'] }));
  put('student_profiles/stu2/educations/e1', { schoolName: 'Lise' });

  put('internship_postings/postA', posting('compA', 'published'));
  put('internship_postings/draftA', posting('compA', 'draft'));
  put('internship_postings/postB', posting('compB', 'published', { applicationCount: 1, createdBy: 'ownerB' }));

  put('applications/postB_stu2', application('postB', 'compB', 'stu2', 'pending'));
  put('notifications/n1', notification('stu1', 'ownerA'));
  put('audit_logs/log1', { actorId: 'admin1', actorRole: 'admin', action: 'user.activated',
    targetType: 'user', targetId: 'stu1', createdAt: past });
  put('sectors/sec_software', { name: 'Yazılım', isActive: true, order: 1 });
  put('roles/student', { name: 'Öğrenci', level: 10, isSystem: true, updatedAt: past });
  await b.commit();
}

// ---------- Uygulamanın gerçek yazma akışları ----------
/** Başvuru yapma batch'i – modules/application.md §6.1. */
function applyBatch(uid, postingId = 'postA', companyId = 'compA') {
  const db = as(uid);
  const appRef = doc(db, `applications/${postingId}_${uid}`);
  const b = writeBatch(db);
  b.set(appRef, application(postingId, companyId, uid, 'pending', now()));
  b.set(doc(collection(appRef, 'status_history')), {
    fromStatus: null, toStatus: 'pending', changedBy: uid, changedByRole: 'student', changedAt: serverTimestamp(),
  });
  b.update(doc(db, `internship_postings/${postingId}`), { applicationCount: increment(1) });
  b.update(doc(db, `student_profiles/${uid}`), {
    visibleToCompanyIds: arrayUnion(companyId), updatedAt: serverTimestamp(),
  });
  b.set(doc(collection(db, 'notifications')), notification('ownerA', uid, {
    type: 'new_application', createdAt: serverTimestamp(),
  }));
  return b.commit();
}

/** Şirketin durum değiştirmesi – modules/application.md §6.2 ve §6.3. */
function decideBatch(to, { withCounter = to === 'accepted', postingExtra = {} } = {}) {
  const db = as('ownerB');
  const appRef = doc(db, 'applications/postB_stu2');
  const b = writeBatch(db);
  b.update(appRef, { status: to, updatedAt: serverTimestamp() });
  b.set(doc(collection(appRef, 'status_history')), {
    fromStatus: 'x', toStatus: to, changedBy: 'ownerB', changedByRole: 'company', changedAt: serverTimestamp(),
  });
  if (withCounter) {
    b.update(doc(db, 'internship_postings/postB'), {
      acceptedCount: increment(1), updatedAt: serverTimestamp(), ...postingExtra,
    });
  }
  b.set(doc(collection(db, 'notifications')), notification('stu2', 'ownerB', {
    type: 'application_status', createdAt: serverTimestamp(),
  }));
  return b.commit();
}

/** Şirket kaydı batch'i – COMP-R1. */
function registerCompanyBatch(status = 'pending') {
  const db = as('newOwner');
  const b = writeBatch(db);
  b.set(doc(db, 'companies/compN'), company('newOwner', status, now()));
  b.set(doc(db, 'company_members/compN_newOwner'), {
    companyId: 'compN', userId: 'newOwner', title: 'İK', memberRole: 'owner', joinedAt: serverTimestamp(),
  });
  b.update(doc(db, 'users/newOwner'), { companyId: 'compN', updatedAt: serverTimestamp() });
  return b.commit();
}

const interview = (extra = {}) => ({
  applicationId: 'postB_stu2', postingId: 'postB', postingTitle: 'Mobil Stajyer', companyId: 'compB',
  companyName: 'Test A.Ş.', studentId: 'stu2', studentName: 'Test', scheduledAt: fromNow(3),
  durationMinutes: 30, type: 'online', meetingLink: 'https://example.com', status: 'scheduled',
  createdBy: 'ownerB', ...now(), ...extra,
});

// ---------- Kurulum ----------
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-internmeet',
    firestore: { rules: fs.readFileSync(path.join(__dirname, '../../firestore.rules'), 'utf8') },
  });
});
beforeEach(async () => {
  await env.clearFirestore();
  await admin(seed);
});
after(() => env.cleanup());

// ==================== 06 §7 senaryoları ====================
describe('Yetkilendirme senaryoları (06 §7)', () => {
  it('AT-01 öğrenci kayıtta role: admin gönderemez', () =>
    assertFails(setDoc(doc(as('yeni'), 'users/yeni'), user('yeni', 'admin', now()))));

  it('AT-02 öğrenci kendi rolünü admin yapamaz', () =>
    assertFails(updateDoc(doc(as('stu1'), 'users/stu1'), { role: 'admin', updatedAt: serverTimestamp() })));

  it('AT-03 misafir yayındaki ilanları listeler', () =>
    assertSucceeds(getDocs(query(collection(guest(), 'internship_postings'), where('status', '==', 'published')))));

  it('AT-04 misafir filtresiz tüm ilanları okuyamaz', () =>
    assertFails(getDocs(collection(guest(), 'internship_postings'))));

  it('AT-05 onaysız şirket yayında ilan oluşturamaz (T-POST-05)', () =>
    assertFails(setDoc(doc(as('ownerP'), 'internship_postings/p1'),
      posting('compP', 'published', { createdBy: 'ownerP', ...now() }))));

  it('AT-06 onaylı şirket ilan oluşturur', () =>
    assertSucceeds(setDoc(doc(as('ownerA'), 'internship_postings/p1'), posting('compA', 'published', now()))));

  it('AT-07 öğrenci aynı ilana ikinci kez başvuramaz (T-APP-09: AT-07…10, AT-12…15)', async () => {
    await assertSucceeds(applyBatch('stu1'));
    await assertFails(applyBatch('stu1'));
  });

  it('AT-08 öğrenci CV\'si eksikken başvuramaz', async () => {
    await patch('student_profiles/stu1', { isCvComplete: false });
    await assertFails(applyBatch('stu1'));
  });

  it('AT-09 öğrenci son başvuru tarihi geçmiş ilana başvuramaz', async () => {
    await patch('internship_postings/postA', { deadline: fromNow(-1) });
    await assertFails(applyBatch('stu1'));
  });

  it('AT-10 şirket A, şirket B\'nin başvurusunu okuyamaz', () =>
    assertFails(getDoc(doc(as('ownerA'), 'applications/postB_stu2'))));

  it('AT-11 şirket kendisine başvurmamış öğrencinin CV\'sini okuyamaz', async () => {
    await assertFails(getDoc(doc(as('ownerA'), 'student_profiles/stu2')));
    await assertFails(getDocs(collection(as('ownerA'), 'student_profiles/stu2/educations')));
  });

  it('AT-12 kontenjanı dolu ilanda başvuru kabul edilemez', async () => {
    await patch('applications/postB_stu2', { status: 'reviewing' });
    await patch('internship_postings/postB', { quota: 1, acceptedCount: 1 });
    await assertFails(decideBatch('accepted'));
    await assertFails(decideBatch('accepted', { withCounter: false }));
  });

  it('AT-13 şirket pending başvuruyu doğrudan accepted yapamaz', () =>
    assertFails(decideBatch('accepted')));

  it('AT-14 öğrenci başvurusunu accepted yapamaz', async () => {
    await patch('applications/postB_stu2', { status: 'reviewing' });
    await assertFails(updateDoc(doc(as('stu2'), 'applications/postB_stu2'),
      { status: 'accepted', updatedAt: serverTimestamp() }));
  });

  it('AT-15 öğrenci pending başvurusunu geri çeker', () =>
    assertSucceeds(updateDoc(doc(as('stu2'), 'applications/postB_stu2'),
      { status: 'withdrawn', updatedAt: serverTimestamp() })));

  it('AT-16 kullanıcı başkasının bildirimini okuyamaz (T-NOT-04)', () =>
    assertFails(getDoc(doc(as('stu2'), 'notifications/n1'))));

  it('AT-17 kariyer merkezi şirketi onaylar', () =>
    assertSucceeds(updateDoc(doc(as('career1'), 'companies/compP'), {
      status: 'approved', reviewedBy: 'career1', reviewedAt: serverTimestamp(), updatedAt: serverTimestamp(),
    })));

  it('AT-18 şirket kendini onaylayamaz (T-COMP-05)', () =>
    assertFails(updateDoc(doc(as('ownerP'), 'companies/compP'),
      { status: 'approved', updatedAt: serverTimestamp() })));

  it('AT-19 admin audit log silemez (T-USR-04)', () =>
    assertFails(deleteDoc(doc(as('admin1'), 'audit_logs/log1'))));

  it('AT-20 pasif kullanıcı ilan oluşturamaz', () =>
    assertFails(setDoc(doc(as('passive'), 'internship_postings/p1'),
      posting('compA', 'draft', { createdBy: 'passive', ...now() }))));
});

// ==================== Ek kontroller ====================
// Yukarıdaki "reddedilir" testlerinin doğru sebeple reddedildiğini göstermek için
// aynı akışların geçerli halleri de denenir; ayrıca 06 §6.2'deki ek kurallar sınanır.
describe('Geçerli akışlar kabul edilir', () => {
  it('EK-01 öğrenci ve şirket kaydı', async () => {
    await assertSucceeds(setDoc(doc(as('yeni1'), 'users/yeni1'), user('yeni1', 'student', now())));
    await assertSucceeds(setDoc(doc(as('yeni2'), 'users/yeni2'), user('yeni2', 'company', now())));
  });
  it('EK-02 girişte yalnızca lastLoginAt güncellenir', () =>
    assertSucceeds(updateDoc(doc(as('stu1'), 'users/stu1'), { lastLoginAt: serverTimestamp() })));
  it('EK-03 şirket kaydı tek batch\'te yazılır', () => assertSucceeds(registerCompanyBatch()));
  it('EK-04 durum akışı: reviewing → interview → accepted (son kontenjanda ilan kapanır)', async () => {
    await patch('internship_postings/postB', { quota: 1 });
    await assertSucceeds(decideBatch('reviewing'));
    await assertSucceeds(decideBatch('interview'));
    await assertSucceeds(decideBatch('accepted', { postingExtra: { status: 'closed', closedReason: 'quota_full' } }));
  });
  it('EK-05 şirket kendisine başvuran öğrencinin CV\'sini okur', async () => {
    await assertSucceeds(getDoc(doc(as('ownerB'), 'student_profiles/stu2')));
    await assertSucceeds(getDocs(collection(as('ownerB'), 'student_profiles/stu2/educations')));
  });
  it('EK-06 şirket mülakat planlar, öğrenci başvuruyu geri çekince iptal eder', async () => {
    await patch('applications/postB_stu2', { status: 'interview' });
    await assertSucceeds(setDoc(doc(as('ownerB'), 'interviews/i1'), interview()));
    const db = as('stu2');
    const cancel = { status: 'cancelled', updatedAt: serverTimestamp() };
    await assertFails(updateDoc(doc(db, 'interviews/i1'), cancel)); // başvuru geri çekilmeden olmaz
    const b = writeBatch(db);
    b.update(doc(db, 'applications/postB_stu2'), { status: 'withdrawn', updatedAt: serverTimestamp() });
    b.update(doc(db, 'interviews/i1'), cancel);
    await assertSucceeds(b.commit());
  });
  it('EK-07 kariyer merkezi ilanı kaldırır (ilan + sayaç + audit log)', () => {
    const db = as('career1');
    const b = writeBatch(db);
    b.update(doc(db, 'internship_postings/postA'),
      { status: 'closed', closedReason: 'by_career_center', updatedAt: serverTimestamp() });
    b.update(doc(db, 'companies/compA'), { activePostingCount: increment(-1), updatedAt: serverTimestamp() });
    b.set(doc(db, 'audit_logs/log2'), { actorId: 'career1', actorRole: 'career_center', action: 'posting.removed',
      targetType: 'posting', targetId: 'postA', createdAt: serverTimestamp() });
    return assertSucceeds(b.commit());
  });
  it('EK-08 reddedilen şirket düzenleyip tekrar gönderir', async () => {
    await patch('companies/compP', { status: 'rejected', rejectionReason: 'Vergi no hatalı' });
    await assertSucceeds(updateDoc(doc(as('ownerP'), 'companies/compP'),
      { taxNumber: '9876543210', status: 'pending', updatedAt: serverTimestamp() }));
  });
  it('EK-09 admin rol değiştirir, sektör ekler', async () => {
    await assertSucceeds(updateDoc(doc(as('admin1'), 'users/stu1'),
      { role: 'career_center', updatedAt: serverTimestamp() }));
    await assertSucceeds(setDoc(doc(as('admin1'), 'sectors/yeni'), { name: 'Yeni', isActive: true, order: 99 }));
  });
  it('EK-21 öğrenci ve şirket kendi hesabını kapatır (AUTH-R7)', async () => {
    const close = { isActive: false, updatedAt: serverTimestamp() };
    await assertSucceeds(updateDoc(doc(as('stu1'), 'users/stu1'), close));
    await assertSucceeds(updateDoc(doc(as('ownerA'), 'users/ownerA'), close));
  });
  it('EK-23 öğrenci CV\'sini oluşturur: profil, users.fullName ve eğitim (CV-R4, CV-R7)', async () => {
    await admin((db) => setDoc(doc(db, 'users/yeniOgr'), user('yeniOgr', 'student')));
    const save = (uid) => {
      const db = as(uid);
      const { visibleToCompanyIds, ...data } = profile('yeniOgr', { fullName: 'Yeni Ad', updatedAt: serverTimestamp() });
      const b = writeBatch(db);
      b.set(doc(db, 'student_profiles/yeniOgr'), data, { merge: true });
      b.update(doc(db, 'users/yeniOgr'), { fullName: 'Yeni Ad', updatedAt: serverTimestamp() });
      return b.commit();
    };
    await assertFails(save('stu1')); // başkasının CV'si
    await assertSucceeds(save('yeniOgr'));
    // Başvurusu olmayan öğrencide visibleToCompanyIds alanı yoktur; şirket okuyamaz (CV-R6).
    await assertFails(getDoc(doc(as('ownerB'), 'student_profiles/yeniOgr')));

    const db = as('yeniOgr');
    const b = writeBatch(db);
    b.set(doc(db, 'student_profiles/yeniOgr/educations/e1'), { schoolName: 'Test' });
    b.update(doc(db, 'student_profiles/yeniOgr'),
      { completionRate: 50, isCvComplete: true, updatedAt: serverTimestamp() });
    await assertSucceeds(b.commit());
  });
  it('EK-24 kariyer merkezi kararı bildirim ve işlem kaydıyla birlikte yazar (COMP-R4, COMP-R5)', async () => {
    const review = (status, rejectionReason) => {
      const db = as('career1');
      const b = writeBatch(db);
      b.update(doc(db, 'companies/compP'), { status, rejectionReason, reviewedBy: 'career1',
        reviewedAt: serverTimestamp(), updatedAt: serverTimestamp() });
      b.set(doc(collection(db, 'notifications')), notification('ownerP', 'career1',
        { type: 'company_review', relatedType: 'company', relatedId: 'compP', createdAt: serverTimestamp() }));
      b.set(doc(collection(db, 'audit_logs')), { actorId: 'career1', actorRole: 'career_center',
        action: `company.${status}`, targetType: 'company', targetId: 'compP',
        details: { companyName: 'Test A.Ş.' }, createdAt: serverTimestamp() });
      return b.commit();
    };
    await assertSucceeds(getDocs(query(collection(as('career1'), 'companies'), where('status', '==', 'pending'))));
    await assertFails(review('rejected', 'kısa'));
    await assertSucceeds(review('rejected', 'Vergi numarası hatalı.'));
    // Şirket düzeltip yeniden gönderir (COMP-R6), sonra onaylanır.
    await assertSucceeds(updateDoc(doc(as('ownerP'), 'companies/compP'),
      { taxNumber: '9876543210', status: 'pending', updatedAt: serverTimestamp() }));
    await assertSucceeds(review('approved', null));
    await assertSucceeds(getDoc(doc(guest(), 'companies/compP')));
  });
  it('EK-25 şirket adını 30 ilanındaki kopyalarla birlikte değiştirir (COMP-R7)', async () => {
    await admin((db) => {
      const b = writeBatch(db);
      for (let i = 0; i < 30; i++) b.set(doc(db, `internship_postings/a${i}`), posting('compA', 'published'));
      return b.commit();
    });
    const db = as('ownerA');
    const mine = await getDocs(query(collection(db, 'internship_postings'), where('companyId', '==', 'compA')));
    const b = writeBatch(db);
    b.update(doc(db, 'companies/compA'), { name: 'Yeni Ad', updatedAt: serverTimestamp() });
    mine.forEach((d) => b.update(d.ref, { companyName: 'Yeni Ad', updatedAt: serverTimestamp() }));
    await assertSucceeds(b.commit());
  });
  it('EK-26 şirket ilanı ve sayacı birlikte yayınlar, kapatır, siler (POST-R3, POST-R9)', async () => {
    const change = (uid, comp, postingData, countChange) => {
      const db = as(uid);
      const b = writeBatch(db);
      const ref = doc(db, postingData.path);
      if (postingData.remove) b.delete(ref); else b.update(ref, { ...postingData.set, updatedAt: serverTimestamp() });
      b.update(doc(db, `companies/${comp}`), { activePostingCount: increment(countChange), updatedAt: serverTimestamp() });
      return b.commit();
    };
    const publish = { status: 'published', closedReason: null, publishedAt: serverTimestamp() };
    await assertSucceeds(change('ownerA', 'compA', { path: 'internship_postings/draftA', set: publish }, 1));
    await assertSucceeds(change('ownerA', 'compA',
      { path: 'internship_postings/draftA', set: { status: 'closed', closedReason: 'by_company' } }, -1));
    await assertSucceeds(change('ownerA', 'compA', { path: 'internship_postings/draftA', set: publish }, 1));
    await assertSucceeds(change('ownerA', 'compA', { path: 'internship_postings/draftA', remove: true }, -1));
    await assertFails(deleteDoc(doc(as('ownerB'), 'internship_postings/postB'))); // başvurusu var
    // Onaysız şirket taslak yazar ama yayınlayamaz (POST-R2).
    await assertSucceeds(setDoc(doc(as('ownerP'), 'internship_postings/draftP'),
      posting('compP', 'draft', { createdBy: 'ownerP', ...now() })));
    await assertFails(change('ownerP', 'compP', { path: 'internship_postings/draftP', set: publish }, 1));
  });
  it('EK-27 kariyer merkezinin kaldırdığı ilanı şirket yeniden yayınlayamaz (FR-POST-07)', async () => {
    await patch('internship_postings/postA', { status: 'closed', closedReason: 'by_career_center' });
    const ref = doc(as('ownerA'), 'internship_postings/postA');
    await assertFails(updateDoc(ref, { status: 'published', closedReason: null, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(ref, { closedReason: 'by_company', updatedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(ref, { companyName: 'Yeni Ad', updatedAt: serverTimestamp() }));
  });
  it('EK-28 misafir arama, filtre ve şirket ilanı sorgularını yapar; kapalı ilanı okuyamaz', async () => {
    await patch('internship_postings/postA', { publishedAt: serverTimestamp() });
    const published = [collection(guest(), 'internship_postings'), where('status', '==', 'published')];
    const found = await assertSucceeds(getDocs(query(...published, where('searchKeywords', 'array-contains', 'mobil'),
      where('cityId', '==', '06'), where('sectorId', '==', 'sec_software'), where('workMode', '==', 'onsite'),
      orderBy('publishedAt', 'desc'), limit(20))));
    assert.equal(found.size, 1);
    await assertSucceeds(getDocs(query(...published, where('companyId', '==', 'compA'))));
    await assertFails(getDoc(doc(guest(), 'internship_postings/draftA')));
  });
  it('EK-29 öğrenci ilanı kaydeder ve kaldırır; başkasının kayıtlarını göremez (POST-R12)', async () => {
    const path = 'users/stu1/saved_postings/postA';
    await assertSucceeds(setDoc(doc(as('stu1'), path), { postingId: 'postA', postingTitle: 'Mobil Stajyer',
      companyName: 'Test A.Ş.', cityName: 'Ankara', deadline: fromNow(10), savedAt: serverTimestamp() }));
    await assertSucceeds(getDocs(query(collection(as('stu1'), 'users/stu1/saved_postings'), orderBy('savedAt', 'desc'))));
    await assertFails(getDocs(collection(as('stu2'), 'users/stu1/saved_postings')));
    await assertSucceeds(deleteDoc(doc(as('stu1'), path)));
  });
  it('EK-30 öğrenci başvurmadan önce ilanı, şirketi ve eski başvurusunu okuyabilir', async () => {
    const mine = (uid, studentId) => getDocs(query(collection(as(uid), 'applications'),
      where('studentId', '==', studentId), where('postingId', '==', 'postA'), limit(1)));
    assert.equal((await assertSucceeds(mine('stu1', 'stu1'))).size, 0);
    await assertFails(mine('stu1', 'stu2'));
    await assertSucceeds(getDoc(doc(as('stu1'), 'internship_postings/postA')));
    await assertSucceeds(getDoc(doc(as('stu1'), 'companies/compA')));
    await assertSucceeds(applyBatch('stu1'));
    assert.equal((await assertSucceeds(mine('stu1', 'stu1'))).size, 1);
  });
  it('EK-31 şirket ilana göre süzer; companyId koşulu olmayan sorgu reddedilir', async () => {
    const apps = collection(as('ownerB'), 'applications');
    const newest = [orderBy('createdAt', 'desc'), limit(50)];
    await assertSucceeds(getDocs(query(apps, where('companyId', '==', 'compB'), where('postingId', '==', 'postB'), ...newest)));
    await assertFails(getDocs(query(apps, where('postingId', '==', 'postB'), ...newest)));
  });
  it('EK-32 son kontenjan: kabul + ilan kapanır + yayındaki ilan sayısı azalır (POST-R3, POST-R6)', async () => {
    await patch('applications/postB_stu2', { status: 'reviewing' });
    await patch('internship_postings/postB', { quota: 1 });
    await patch('companies/compB', { activePostingCount: 1 });
    const db = as('ownerB');
    const b = writeBatch(db);
    b.update(doc(db, 'applications/postB_stu2'), { status: 'accepted', updatedAt: serverTimestamp() });
    b.set(doc(collection(db, 'applications/postB_stu2/status_history')), { fromStatus: 'reviewing',
      toStatus: 'accepted', changedBy: 'ownerB', changedByRole: 'company', note: null, changedAt: serverTimestamp() });
    b.update(doc(db, 'internship_postings/postB'),
      { acceptedCount: 1, status: 'closed', closedReason: 'quota_full', updatedAt: serverTimestamp() });
    b.update(doc(db, 'companies/compB'), { activePostingCount: increment(-1), updatedAt: serverTimestamp() });
    await assertSucceeds(b.commit());
  });
  it('EK-33 öğrenci geri çekerken kendi planlanmış mülakatlarını sorgular', async () => {
    const scheduled = (uid) => getDocs(query(collection(as(uid), 'interviews'), where('studentId', '==', 'stu2'),
      where('applicationId', '==', 'postB_stu2'), where('status', '==', 'scheduled')));
    await assertSucceeds(scheduled('stu2'));
    await assertFails(scheduled('stu1'));
  });
  // Mülakatı kurallara takılmadan hazırlar (ör. saati geçmiş mülakat).
  const putInterview = async (extra) => {
    await patch('applications/postB_stu2', { status: 'interview' });
    await env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), 'interviews/i1'), interview(extra)));
  };
  const editInterview = (uid, data) =>
    updateDoc(doc(as(uid), 'interviews/i1'), { ...data, updatedAt: serverTimestamp() });

  it('EK-34 linksiz, geçmiş tarihli ya da süresi hatalı mülakat planlanamaz (INT-R2, INT-R3)', async () => {
    await patch('applications/postB_stu2', { status: 'interview' });
    const create = (extra) => setDoc(doc(as('ownerB'), 'interviews/i1'), interview(extra));
    await assertFails(create({ meetingLink: null }));
    await assertFails(create({ meetingLink: 'zoom' }));
    await assertFails(create({ scheduledAt: fromNow(-1) }));
    await assertFails(create({ durationMinutes: 5 }));
    await assertFails(create({ type: 'onsite', meetingLink: null }));
    await assertSucceeds(create({ type: 'onsite', meetingLink: null, location: 'Kızılay, Ankara' }));
  });
  it('EK-35 aynı ID ile ikinci mülakat planlanamaz (INT-R5)', async () => {
    await putInterview();
    await assertFails(setDoc(doc(as('ownerB'), 'interviews/i1'), interview({ scheduledAt: fromNow(5) })));
  });
  it('EK-36 şirket planlanmış mülakatı günceller ve iptal eder; iptal edilen değiştirilemez', async () => {
    await putInterview();
    await assertSucceeds(editInterview('ownerB', { scheduledAt: fromNow(4), note: 'Kimlik getirin.' }));
    await assertFails(editInterview('ownerB', { scheduledAt: fromNow(-1) }));
    await assertFails(editInterview('ownerB', { studentName: 'Başkası' }));
    await assertFails(editInterview('ownerA', { status: 'cancelled' }));
    await assertSucceeds(editInterview('ownerB', { status: 'cancelled' }));
    await assertFails(editInterview('ownerB', { status: 'scheduled' }));
  });
  it('EK-37 sonuç yalnızca mülakat saatinden sonra girilir (INT-R6)', async () => {
    const result = { status: 'completed', result: 'positive', evaluation: null };
    await putInterview();
    await assertFails(editInterview('ownerB', result));
    await putInterview({ scheduledAt: fromNow(-1) });
    await assertFails(editInterview('stu2', result));
    await assertFails(editInterview('ownerB', { ...result, result: 'belki' }));
    await assertSucceeds(editInterview('ownerB', result));
  });
  it('EK-38 mülakat sorguları: öğrencinin listesi, başvurunun mülakatları', async () => {
    await putInterview();
    const list = (uid, ...where_) => getDocs(query(collection(as(uid), 'interviews'), ...where_));
    const ofApp = where('applicationId', '==', 'postB_stu2');
    await assertSucceeds(list('stu2', where('studentId', '==', 'stu2'), orderBy('scheduledAt')));
    await assertSucceeds(list('stu2', ofApp, where('studentId', '==', 'stu2')));
    await assertSucceeds(list('ownerB', ofApp, where('companyId', '==', 'compB')));
    await assertFails(list('ownerA', ofApp, where('companyId', '==', 'compB')));
    await assertFails(list('stu1', ofApp));
  });
  it('EK-39 bildirim listesi ve okunmamışlar yalnızca sahibine açıktır', async () => {
    const list = (uid, ...rest) =>
      getDocs(query(collection(as(uid), 'notifications'), where('userId', '==', 'stu1'), ...rest));
    await assertSucceeds(list('stu1', orderBy('createdAt', 'desc'), limit(30)));
    assert.equal((await assertSucceeds(list('stu1', where('isRead', '==', false), limit(10)))).size, 1);
    await assertFails(list('stu2', limit(30)));
  });
  it('EK-40 bildirimde yalnızca isRead değişir; sahibi silebilir', async () => {
    const ref = (uid) => doc(as(uid), 'notifications/n1');
    await assertFails(updateDoc(ref('stu1'), { isRead: true, title: 'Değişti' }));
    await assertFails(updateDoc(ref('stu2'), { isRead: true }));
    await assertSucceeds(updateDoc(ref('stu1'), { isRead: true }));
    await assertFails(deleteDoc(ref('stu2')));
    await assertSucceeds(deleteDoc(ref('stu1')));
  });
  it('EK-41 ana sayfa sayıları: personel hepsini, şirket yalnızca kendininkini sayar', async () => {
    const count = (uid, name, ...rest) => getCountFromServer(query(collection(as(uid), name), ...rest));
    for (const uid of ['career1', 'admin1']) {
      for (const name of ['users', 'companies', 'internship_postings', 'applications']) {
        await assertSucceeds(count(uid, name));
      }
    }
    for (const name of ['users', 'companies', 'applications']) await assertFails(count('stu1', name));
    const newOf = (uid) => count(uid, 'applications', where('companyId', '==', 'compB'), where('status', '==', 'pending'));
    assert.equal((await assertSucceeds(newOf('ownerB'))).data().count, 1);
    await assertFails(newOf('ownerA'));
  });
  it('EK-42 rapor sorguları: sistem geneli personele, şirket dağılımı yalnızca o şirkete açık', async () => {
    const col = (uid, name) => collection(as(uid), name);
    const countOf = (...q) => getCountFromServer(query(...q));
    const top = (uid) => getDocs(query(col(uid, 'internship_postings'), orderBy('applicationCount', 'desc'), limit(5)));
    const status = (uid, ...rest) => countOf(col(uid, 'applications'), ...rest, where('status', '==', 'accepted'));
    for (const uid of ['career1', 'admin1']) {
      assert.equal((await assertSucceeds(top(uid))).docs[0].id, 'postB');
      await assertSucceeds(status(uid));
      await assertSucceeds(countOf(col(uid, 'internship_postings'),
        where('status', '==', 'published'), where('sectorId', '==', 'sec_software')));
    }
    await assertSucceeds(status('ownerB', where('companyId', '==', 'compB')));
    await assertFails(status('ownerA', where('companyId', '==', 'compB')));
    for (const uid of ['stu1', 'ownerA']) {
      await assertFails(top(uid));
      await assertFails(status(uid));
    }
  });
  it('EK-10 şirket ve öğrenci kendi başvuru listesini sorgular', async () => {
    await assertSucceeds(getDocs(query(collection(as('stu2'), 'applications'), where('studentId', '==', 'stu2'))));
    await assertSucceeds(getDocs(query(collection(as('ownerB'), 'applications'),
      where('companyId', '==', 'compB'), where('postingId', '==', 'postB'))));
  });
});

describe('Kötüye kullanım engellenir', () => {
  it('EK-11 başvuru yapmadan ilanın başvuru sayacı artırılamaz', () =>
    assertFails(updateDoc(doc(as('stu1'), 'internship_postings/postA'), { applicationCount: increment(1) })));
  it('EK-12 şirket başvuru sayacını sıfırlayamaz, kabul sayacını düşüremez', async () => {
    await patch('internship_postings/postB', { acceptedCount: 1 });
    const ref = doc(as('ownerB'), 'internship_postings/postB');
    await assertFails(updateDoc(ref, { applicationCount: 0, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(ref, { acceptedCount: 0, updatedAt: serverTimestamp() }));
  });
  it('EK-13 cihaz saatiyle kayıt yazılamaz (DB-12)', () =>
    assertFails(setDoc(doc(as('ownerA'), 'internship_postings/p1'), posting('compA', 'draft'))));
  it('EK-14 eksik ya da hatalı alanla ilan oluşturulamaz', async () => {
    const { quota, ...noQuota } = posting('compA', 'draft', now());
    await assertFails(setDoc(doc(as('ownerA'), 'internship_postings/p1'), noQuota));
    await assertFails(setDoc(doc(as('ownerA'), 'internship_postings/p2'), posting('compA', 'draft', { ...now(), quota: '2' })));
  });
  it('EK-15 durum geçmişine gerçekle uyuşmayan kayıt yazılamaz', () =>
    assertFails(setDoc(doc(as('ownerB'), 'applications/postB_stu2/status_history/h1'), {
      toStatus: 'accepted', changedBy: 'ownerB', changedByRole: 'company', changedAt: serverTimestamp(),
    })));
  it('EK-16 başka şirketin başvurusuna mülakat planlanamaz', async () => {
    await patch('applications/postB_stu2', { status: 'interview' });
    await assertFails(setDoc(doc(as('ownerA'), 'interviews/i1'), interview({ companyId: 'compA', createdBy: 'ownerA' })));
  });
  it('EK-17 gerekçesiz şirket reddedilemez', () =>
    assertFails(updateDoc(doc(as('career1'), 'companies/compP'), {
      status: 'rejected', reviewedBy: 'career1', reviewedAt: serverTimestamp(), updatedAt: serverTimestamp(),
    })));
  it('EK-18 şirket kendini onaylı olarak kaydedemez', () => assertFails(registerCompanyBatch('approved')));
  it('EK-22 hesap kapatma istisnası başka bir değişikliğe izin vermez (DB-06)', async () => {
    const at = { updatedAt: serverTimestamp() };
    await assertFails(updateDoc(doc(as('stu1'), 'users/stu1'), { isActive: false, role: 'admin', ...at }));
    await assertFails(updateDoc(doc(as('stu1'), 'users/stu1'), { isActive: false }));       // zaman damgası yok
    await assertFails(updateDoc(doc(as('stu1'), 'users/stu2'), { isActive: false, ...at })); // başkasının hesabı
    await assertFails(updateDoc(doc(as('career1'), 'users/career1'), { isActive: false, ...at }));
    await assertFails(updateDoc(doc(as('passive'), 'users/passive'), { isActive: true, ...at })); // geri açamaz
  });
  it('EK-19 roller silinemez; öğrenci sektör ekleyemez (T-SYS-03)', async () => {
    await assertFails(deleteDoc(doc(as('admin1'), 'roles/student')));
    await assertFails(setDoc(doc(as('stu1'), 'sectors/yeni'), { name: 'Yeni', isActive: true, order: 99 }));
  });
  it('EK-43 kullanıcı yönetimi: rol değişikliği işlem kaydıyla yazılır, listeyi personel dışında kimse okuyamaz', async () => {
    const change = (uid, actorRole, data) => {
      const db = as(uid);
      const b = writeBatch(db);
      b.update(doc(db, 'users/stu1'), { ...data, updatedAt: serverTimestamp() });
      b.set(doc(collection(db, 'audit_logs')), { actorId: uid, actorRole, action: 'user.role_changed',
        targetType: 'user', targetId: 'stu1', details: { userName: 'Test' }, createdAt: serverTimestamp() });
      return b.commit();
    };
    await assertFails(change('career1', 'career_center', { role: 'career_center' }));
    await assertFails(change('stu1', 'student', { role: 'career_center' }));
    await assertSucceeds(change('admin1', 'admin', { role: 'career_center' }));
    await assertSucceeds(change('admin1', 'admin', { isActive: false }));

    const col = (uid) => collection(as(uid), 'users');
    const search = (uid) => getDocs(query(col(uid), where('role', '==', 'student'),
      where('email', '>=', 'stu'), where('email', '<', 'stu\uf8ff'), orderBy('email'), limit(20)));
    assert.equal((await assertSucceeds(search('admin1'))).size >= 1, true);
    await assertFails(search('stu2'));
    await assertSucceeds(getCountFromServer(query(col('admin1'), where('role', '==', 'admin'), where('isActive', '==', true))));
  });
  it('EK-44 işlem kayıtlarını yalnızca admin okur; kayıt değiştirilemez (FR-ADM-07, DB-11)', async () => {
    const logs = (uid) => getDocs(query(collection(as(uid), 'audit_logs'),
      where('action', '==', 'user.activated'), orderBy('createdAt', 'desc'), limit(20)));
    assert.equal((await assertSucceeds(logs('admin1'))).size, 1);
    await assertFails(logs('career1'));
    await assertFails(logs('stu1'));
    await assertFails(updateDoc(doc(as('admin1'), 'audit_logs/log1'), { action: 'user.deactivated' }));
  });
  it('EK-45 rol yetkisini yalnızca admin, işlem kaydıyla birlikte değiştirir; rolleri giriş yapan okur (ROLE-R5)', async () => {
    const change = (uid, actorRole) => {
      const db = as(uid);
      const b = writeBatch(db);
      b.update(doc(db, 'roles/student'), { permissionIds: arrayUnion('saved.create'), updatedAt: serverTimestamp() });
      b.set(doc(collection(db, 'audit_logs')), { actorId: uid, actorRole, action: 'role.permission_changed',
        targetType: 'role', targetId: 'student', createdAt: serverTimestamp(),
        details: { roleName: 'Öğrenci', permissionId: 'saved.create', isGranted: true } });
      return b.commit();
    };
    await assertFails(change('career1', 'career_center'));
    await assertFails(change('stu1', 'student'));
    await assertSucceeds(change('admin1', 'admin'));
    await assertSucceeds(getDoc(doc(as('stu1'), 'roles/student')));
    await assertFails(getDoc(doc(guest(), 'roles/student')));
  });
  it('EK-46 bütün başvuruları personel listeler ve inceler; başkası listeleyemez, personel değiştiremez (FR-CAR-03)', async () => {
    const all = (uid) => getDocs(query(collection(as(uid), 'applications'), orderBy('createdAt', 'desc'), limit(50)));
    for (const uid of ['career1', 'admin1']) {
      assert.equal((await assertSucceeds(all(uid))).size >= 1, true);
      await assertSucceeds(getDoc(doc(as(uid), 'applications/postB_stu2')));
      await assertSucceeds(getDocs(collection(as(uid), 'applications/postB_stu2/status_history')));
      await assertSucceeds(getDoc(doc(as(uid), 'student_profiles/stu2')));
      await assertFails(updateDoc(doc(as(uid), 'applications/postB_stu2'), { status: 'accepted', updatedAt: serverTimestamp() }));
    }
    for (const uid of ['stu1', 'ownerA']) await assertFails(all(uid));
  });
  it('EK-20 misafir kullanıcı, CV ve başvuru okuyamaz', async () => {
    for (const p of ['users/stu1', 'student_profiles/stu1', 'applications/postB_stu2']) {
      await assertFails(getDoc(doc(guest(), p)));
    }
  });
});

part of 'seed_firestore.dart';

/// Demo hesabı; example.com kimseye ait olmayan, örnekler için ayrılmış alan adıdır.
const demoCompanyEmail = 'demo.sirket@example.com';
const _emulatorDemoPassword = 'emulator-demo-1';
const _demoCompanyId = 'demo_company';
const _demoDataPath = 'tool/seed/demo_data.json';

/// Sunum için örnek şirket ve ilanlar. Uygulamadaki sırayla ve kendi hesaplarıyla yazılır: şirket kaydolur,
/// admin onaylar, şirket yayınlar. Güvenlik kuralları burada da geçerlidir.
/// Tekrar çalıştırılınca var olan kayıtlara dokunulmaz.
Future<void> seedDemoCompany(
  SeedTarget target, {
  required SeedClient admin,
  required Map<String, dynamic> lookups,
}) async {
  final demo = jsonDecode(File(_demoDataPath).readAsStringSync()) as Map<String, dynamic>;
  final password = target.isEmulator ? _emulatorDemoPassword : _askNewPassword();
  final owner = SeedClient(target);
  try {
    await owner._signUpOrSignIn(demoCompanyEmail, password);
    final company = _withLookupNames((demo['company'] as Map).cast<String, Object?>(), lookups);
    await _createAccount(owner, demo['ownerName'] as String);
    await _createCompany(owner, company, title: demo['ownerTitle'] as String);
    await _approve(admin, company['name'] as String);
    var created = 0;
    for (final MapEntry(key: id, value: posting) in (demo['postings'] as Map<String, dynamic>).entries) {
      final data = _withLookupNames((posting as Map).cast<String, Object?>(), lookups);
      if (await _publish(owner, id, data, companyName: company['name'] as String)) created++;
    }
    stdout.writeln('  demo şirket   $demoCompanyEmail, $created yeni ilan yayınlandı');
  } finally {
    owner.close();
  }
}

String _askNewPassword() {
  final password = _ask('Demo şirket hesabı ($demoCompanyEmail) için şifre belirleyin: ', hidden: true);
  final isValid = password.length >= 8 && password.contains(RegExp('[A-Za-z]')) && password.contains(RegExp('[0-9]'));
  if (!isValid) throw const SeedException('Şifre en az 8 karakter olmalı, harf ve rakam içermeli.');
  return password;
}

/// `sectorId`, `cityId` ve yetenek ID'lerinin yanına adlarını da ekler; ilan ve şirkette ikisi de saklanır.
Map<String, Object?> _withLookupNames(Map<String, Object?> data, Map<String, dynamic> lookups) {
  String nameOf(String collection, Object? id) => lookups[collection][id]['name'] as String;
  final skillIds = (data['requiredSkillIds'] as List?)?.cast<String>();
  return {
    ...data,
    'sectorName': nameOf('sectors', data['sectorId']),
    'cityName': nameOf('cities', data['cityId']),
    if (skillIds != null) 'requiredSkillNames': [for (final id in skillIds) nameOf('skills', id)],
  };
}

Future<void> _createAccount(SeedClient owner, String fullName) async {
  if (await owner._fieldsOf('users/${owner._uid}') != null) return;
  await owner._commit([
    owner._create('users/${owner._uid}', {
      'uid': owner._uid,
      'email': demoCompanyEmail,
      'fullName': fullName,
      'role': 'company',
      'isActive': true,
    }, serverTimes: ['createdAt', 'updatedAt']),
  ], token: owner._idToken, what: 'Demo kullanıcı');
}

/// Şirket, yetkili kaydı ve kullanıcının bağlantısı birlikte yazılır (COMP-R1).
Future<void> _createCompany(SeedClient owner, Map<String, Object?> company, {required String title}) async {
  if ((await owner._fieldsOf('users/${owner._uid}'))?['companyId'] != null) return;
  await owner._commit([
    owner._create('companies/$_demoCompanyId', {
      ...company,
      'status': 'pending',
      'ownerId': owner._uid,
      'activePostingCount': 0,
    }, serverTimes: ['createdAt', 'updatedAt']),
    owner._create('company_members/${_demoCompanyId}_${owner._uid}', {
      'companyId': _demoCompanyId,
      'userId': owner._uid,
      'title': title,
      'memberRole': 'owner',
    }, serverTimes: ['joinedAt']),
    owner._update('users/${owner._uid}', {'companyId': _demoCompanyId}),
  ], token: owner._idToken, what: 'Demo şirket');
}

/// Onay ve işlem kaydı birlikte yazılır (COMP-R4).
Future<void> _approve(SeedClient admin, String companyName) async {
  final status = (await admin._fieldsOf('companies/$_demoCompanyId'))?['status']?['stringValue'];
  if (status != 'pending') return;
  await admin._commit([
    admin._update('companies/$_demoCompanyId', {'status': 'approved', 'reviewedBy': admin._uid},
        serverTimes: ['reviewedAt', 'updatedAt']),
    admin._create('audit_logs/demo_company_approved', {
      'actorId': admin._uid,
      'actorRole': 'admin',
      'action': 'company.approved',
      'targetType': 'company',
      'targetId': _demoCompanyId,
      'details': {'companyName': companyName},
    }, serverTimes: ['createdAt']),
  ], token: admin._idToken, what: 'Demo şirket onayı');
}

/// İlan ve şirketin yayındaki ilan sayısı birlikte yazılır (POST-R3). İlan zaten varsa false döner.
Future<bool> _publish(SeedClient owner, String id, Map<String, Object?> posting, {required String companyName}) async {
  if (await owner._fieldsOf('internship_postings/$id') != null) return false;
  final data = {...posting};
  final today = DateTime.now();
  final days = data.remove('deadlineInDays')! as int;
  await owner._commit([
    owner._create('internship_postings/$id', {
      ...data,
      'deadline': DateTime(today.year, today.month, today.day + days, 23, 59, 59),
      'searchKeywords': SearchKeywordBuilder.build(data['title']! as String, companyName),
      'companyId': _demoCompanyId,
      'companyName': companyName,
      'createdBy': owner._uid,
      'acceptedCount': 0,
      'applicationCount': 0,
      'status': 'published',
    }, serverTimes: ['createdAt', 'updatedAt', 'publishedAt']),
    {
      'transform': {
        'document': '${owner._target.documentsPath}/companies/$_demoCompanyId',
        'fieldTransforms': [
          {'fieldPath': 'activePostingCount', 'increment': toFirestoreValue(1)},
          _serverTime('updatedAt'),
        ],
      },
    },
  ], token: owner._idToken, what: 'Demo ilan ($id)');
  return true;
}

Map<String, Object?> _serverTime(String field) => {'fieldPath': field, 'setToServerValue': 'REQUEST_TIME'};

extension on SeedClient {
  Future<void> _signUpOrSignIn(String email, String password) async {
    final res = await _send('POST', '${_target.authBase}/accounts:signUp?key=${_target.apiKey}',
        body: {'email': email, 'password': password, 'returnSecureToken': true});
    final error = '${res.body['error']?['message'] ?? ''}';
    if (res.status != 200 && !error.startsWith('EMAIL_EXISTS')) {
      throw SeedException('Demo hesabı oluşturulamadı: $error');
    }
    // Hesap önceki çalıştırmadan kaldıysa o zaman belirlenen şifre gerekir.
    await signIn(email, password);
  }

  Map<String, dynamic> _create(String path, Map<String, Object?> data, {required List<String> serverTimes}) => {
        'update': _document(path, data),
        'updateTransforms': serverTimes.map(_serverTime).toList(),
        'currentDocument': {'exists': false}, // var olan kaydın üzerine yazılmaz
      };

  Map<String, dynamic> _update(String path, Map<String, Object?> data,
          {List<String> serverTimes = const ['updatedAt']}) =>
      {
        'update': _document(path, data),
        'updateMask': {'fieldPaths': data.keys.toList()},
        'updateTransforms': serverTimes.map(_serverTime).toList(),
        'currentDocument': {'exists': true},
      };

  Map<String, dynamic> _document(String path, Map<String, Object?> data) => {
        'name': '${_target.documentsPath}/$path',
        'fields': data.map((key, value) => MapEntry(key, toFirestoreValue(value))),
      };
}

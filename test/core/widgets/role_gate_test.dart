import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/constants/permission.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/core/widgets/role_gate.dart';

/// role-management.md T-ROLE-02: yetki yoksa çocuk widget çizilmez.
void main() {
  Widget app(Session session) => ProviderScope(
        overrides: [sessionProvider.overrideWithValue(session)],
        child: const MaterialApp(
          home: Scaffold(
            body: RoleGate(
              permission: Permission.postingCreate,
              fallback: Text('yetki yok'),
              child: Text('İlan Oluştur'),
            ),
          ),
        ),
      );

  testWidgets('şirket ilan oluştur butonunu görür', (tester) async {
    await tester.pumpWidget(app(const Session(role: AppRole.company, userId: 'c1')));
    expect(find.text('İlan Oluştur'), findsOneWidget);
    expect(find.text('yetki yok'), findsNothing);
  });

  testWidgets('öğrenci ilan oluştur butonunu görmez (T-ROLE-02)', (tester) async {
    await tester.pumpWidget(app(const Session(role: AppRole.student, userId: 's1')));
    expect(find.text('İlan Oluştur'), findsNothing);
    expect(find.text('yetki yok'), findsOneWidget);
  });
}

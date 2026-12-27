import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/theme/status_colors.dart';
import 'package:internmeet_mobile/core/widgets/status_chip.dart';

/// docs/05 §2.2: durum her zaman metinle de yazılır, renk doğru gruba düşer.
void main() {
  const c = StatusColors.light;

  test('05 §2.2\'deki her durum kodu Türkçe etikete çevrilir', () {
    const expected = {
      'pending': 'Beklemede',
      'reviewing': 'İnceleniyor',
      'interview': 'Mülakat',
      'accepted': 'Kabul Edildi',
      'approved': 'Onaylı',
      'rejected': 'Reddedildi',
      'withdrawn': 'Geri Çekildi',
      'closed': 'Kapalı',
      'published': 'Yayında',
      'draft': 'Taslak',
      'scheduled': 'Planlandı',
      'completed': 'Tamamlandı',
      'cancelled': 'İptal Edildi',
    };
    expected.forEach((code, label) => expect(StatusChip.labelOf(code), label, reason: code));
  });

  test('bilinmeyen durum kodu olduğu gibi yazılır (uygulama çökmez)', () {
    expect(StatusChip.labelOf('yeni_durum'), 'yeni_durum');
  });

  test('renk grupları', () {
    expect(StatusChip.colorOf('accepted', c), c.success);
    expect(StatusChip.colorOf('approved', c), c.success);
    expect(StatusChip.colorOf('published', c), c.success);
    expect(StatusChip.colorOf('rejected', c), c.danger);
    expect(StatusChip.colorOf('pending', c), c.pending);
    expect(StatusChip.colorOf('reviewing', c), c.reviewing);
    expect(StatusChip.colorOf('interview', c), c.interview);
    expect(StatusChip.colorOf('scheduled', c), c.reviewing);
    expect(StatusChip.colorOf('completed', c), c.success);
    expect(StatusChip.colorOf('cancelled', c), c.neutral);
    expect(StatusChip.colorOf('draft', c), c.draft);
    expect(StatusChip.colorOf('withdrawn', c), c.neutral);
    expect(StatusChip.colorOf('closed', c), c.neutral);
    expect(StatusChip.colorOf('bilinmeyen', c), c.neutral);
  });

  testWidgets('ekranda etiket metni görünür', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [StatusColors.light]),
        home: const Scaffold(body: StatusChip(status: 'interview')),
      ),
    );
    expect(find.text('Mülakat'), findsOneWidget);
  });
}

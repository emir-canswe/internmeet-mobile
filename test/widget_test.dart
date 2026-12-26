import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/get_published_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/presentation/providers/posting_providers.dart';

import 'features/posting/fake_posting_repository.dart';

void main() {
  testWidgets('Misafir kullanıcı açılışta ilan listesine yönlenir (S01 → S06)', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        getPublishedPostingsUseCaseProvider
            .overrideWithValue(GetPublishedPostingsUseCase(FakePostingRepository([samplePosting()]))),
      ],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('İlanlar'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsOneWidget);
    expect(find.text('Mobil Uygulama Stajyeri'), findsOneWidget);
  });
}

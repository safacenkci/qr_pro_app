import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qr_pro_app/services/review_service.dart';
import 'package:qr_pro_app/viewmodels/review_prompt_viewmodel.dart';
import 'package:qr_pro_app/viewmodels/scan_viewmodel.dart';

/// Play'e gitmeyen sahte değerlendirme servisi: istekleri sayar.
class _FakeReviewService extends ReviewService {
  _FakeReviewService({this.available = true});

  bool available;
  int requests = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async => requests++;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ProviderContainer makeContainer(_FakeReviewService fake) {
    final container = ProviderContainer(
      overrides: [reviewServiceProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('Review is requested once, at the fifth success', () async {
    final fake = _FakeReviewService();
    final prompt = makeContainer(fake).read(reviewPromptProvider);

    for (var i = 1; i <= 4; i++) {
      expect(await prompt.recordSuccess(), isFalse, reason: 'başarı $i');
    }
    expect(fake.requests, 0);

    expect(await prompt.recordSuccess(), isTrue);
    expect(fake.requests, 1);

    for (var i = 6; i <= 12; i++) {
      expect(await prompt.recordSuccess(), isFalse, reason: 'başarı $i');
    }
    expect(fake.requests, 1);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(ReviewPromptController.requestedKey), isTrue);
  });

  test('Never again after an app restart', () async {
    final first = _FakeReviewService();
    final prompt = makeContainer(first).read(reviewPromptProvider);
    for (var i = 0; i < 5; i++) {
      await prompt.recordSuccess();
    }
    expect(first.requests, 1);

    // Yeni kapsayıcı = uygulama yeniden açıldı; tercihler korunur.
    final second = _FakeReviewService();
    final again = makeContainer(second).read(reviewPromptProvider);
    for (var i = 0; i < 10; i++) {
      await again.recordSuccess();
    }
    expect(second.requests, 0);
  });

  test('Not requested during batch scan; asked on the next success', () async {
    final fake = _FakeReviewService();
    final container = makeContainer(fake);
    final prompt = container.read(reviewPromptProvider);
    for (var i = 0; i < 4; i++) {
      await prompt.recordSuccess();
    }

    container.read(scanViewModelProvider.notifier).toggleBatchMode();
    expect(container.read(scanViewModelProvider).isBatchMode, isTrue);
    expect(await prompt.recordSuccess(), isFalse);
    expect(fake.requests, 0);

    container.read(scanViewModelProvider.notifier).toggleBatchMode();
    expect(await prompt.recordSuccess(), isTrue);
    expect(fake.requests, 1);
  });

  test('Not requested (and not marked) when Play is unavailable', () async {
    final fake = _FakeReviewService(available: false);
    final prompt = makeContainer(fake).read(reviewPromptProvider);
    for (var i = 0; i < 6; i++) {
      await prompt.recordSuccess();
    }
    expect(fake.requests, 0);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(ReviewPromptController.requestedKey), isNull);

    // Play sonradan kullanılabilir olursa bir kez istenir.
    fake.available = true;
    expect(await prompt.recordSuccess(), isTrue);
    expect(await prompt.recordSuccess(), isFalse);
    expect(fake.requests, 1);
  });

  test('A batch session counts once, only if it added a code', () async {
    final container = makeContainer(_FakeReviewService());
    final scan = container.read(scanViewModelProvider.notifier);

    // Boş oturum sayılmaz.
    scan.toggleBatchMode();
    expect(scan.toggleBatchMode(), isFalse);

    scan.toggleBatchMode();
    await scan.onDetected('https://example.com/a');
    await scan.onDetected('https://example.com/b');
    expect(container.read(scanViewModelProvider).batchResults, hasLength(2));
    expect(scan.toggleBatchMode(), isTrue);

    // Eski liste duruyor ama yeni oturumda kod eklenmedi.
    scan.toggleBatchMode();
    expect(scan.toggleBatchMode(), isFalse);
  });
}

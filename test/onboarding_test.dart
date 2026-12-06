// Uygulama da material.dart kullanıyor; material_ui'ye geçiş ayrı iş.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qr_pro_app/l10n/app_localizations.dart';
import 'package:qr_pro_app/main.dart';
import 'package:qr_pro_app/utils/app_theme.dart';
import 'package:qr_pro_app/viewmodels/onboarding_viewmodel.dart';
import 'package:qr_pro_app/views/home_view.dart';
import 'package:qr_pro_app/views/onboarding_view.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpApp(WidgetTester tester, {bool? onboardingDone}) async {
    tester.platformDispatcher.localesTestValue = [const Locale('tr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (onboardingDone != null)
            initialOnboardingDoneProvider.overrideWithValue(onboardingDone),
        ],
        child: const QrProApp(),
      ),
    );
    await tester.pump();
  }

  Future<void> tapNext(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('onboarding_next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('First launch shows the walkthrough before the home screen', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.byType(OnboardingView), findsOneWidget);
    // Ana ekran (ve kamera) henüz kurulmaz.
    expect(find.byType(HomeView), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Saniyeler içinde tara'), findsOneWidget);
    expect(find.text('Atla'), findsOneWidget);
    expect(find.text('İleri'), findsOneWidget);
  });

  testWidgets('Skip goes to the home screen and is remembered', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('onboarding_skip')));
    await tester.pump();
    await tester.pump();

    expect(find.byType(OnboardingView), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(await OnboardingViewModel.loadSaved(), isTrue);
  });

  testWidgets('Next through all pages, then Get started opens home', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Saniyeler içinde tara'), findsOneWidget);
    await tapNext(tester);
    expect(find.text('Kendi QR kodunu oluştur'), findsOneWidget);
    await tapNext(tester);
    expect(find.text('Geçmişin elinin altında'), findsOneWidget);
    await tapNext(tester);
    expect(find.text('Gizli ve sade'), findsOneWidget);
    // Son sayfada düğme "Başla", Atla gizli.
    expect(find.text('Başla'), findsOneWidget);
    expect(find.text('İleri'), findsNothing);
    expect(
      tester.widget<Visibility>(
        find.ancestor(
          of: find.byKey(const ValueKey('onboarding_skip')),
          matching: find.byType(Visibility),
        ),
      ).visible,
      isFalse,
    );

    await tapNext(tester);
    expect(find.byType(OnboardingView), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(await OnboardingViewModel.loadSaved(), isTrue);
  });

  testWidgets('Swiping also changes the page', (tester) async {
    await pumpApp(tester);
    await tester.drag(
      find.byKey(const ValueKey('onboarding_pages')),
      const Offset(-500, 0),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Kendi QR kodunu oluştur'), findsOneWidget);
  });

  testWidgets('Walkthrough is not shown when the flag is set', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_done_v1': true});
    expect(await OnboardingViewModel.loadSaved(), isTrue);

    await pumpApp(tester, onboardingDone: true);
    expect(find.byType(OnboardingView), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Small screen with large text: no overflow on any page', (
    tester,
  ) async {
    // 320 × 480 dp, yazı ölçeği 2.
    tester.view.physicalSize = const Size(640, 960);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final brightness in Brightness.values) {
      var finished = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(brightness),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OnboardingView(onFinished: () => finished = true),
        ),
      );
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        expect(tester.takeException(), isNull, reason: 'sayfa ${i + 1}');
        await tapNext(tester);
      }
      expect(tester.takeException(), isNull);
      expect(finished, isTrue);
    }
  });
}

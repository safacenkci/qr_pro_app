import 'package:flutter/foundation.dart';
// Uygulama da material.dart kullanıyor; material_ui'ye geçiş ayrı iş.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qr_pro_app/config/app_config.dart';
import 'package:qr_pro_app/l10n/app_localizations.dart';
import 'package:qr_pro_app/services/feedback_service.dart';
import 'package:qr_pro_app/services/review_service.dart';
import 'package:qr_pro_app/services/url_service.dart';
import 'package:qr_pro_app/utils/app_theme.dart';
import 'package:qr_pro_app/utils/store_platform.dart';
import 'package:qr_pro_app/views/help_view.dart';
import 'package:qr_pro_app/views/onboarding_view.dart';
import 'package:qr_pro_app/views/settings_view.dart';

/// Dış uygulama açmayan sahte adres servisi: istenen adresleri kaydeder.
class _FakeUrlService extends UrlService {
  _FakeUrlService({this.mailOk = true});

  final bool mailOk;
  final mailtos = <Uri>[];
  final externals = <String>[];

  @override
  Future<bool> openMailto(Uri uri) async {
    mailtos.add(uri);
    return mailOk;
  }

  @override
  Future<bool> openExternal(String url) async {
    externals.add(url);
    return true;
  }
}

class _FakeReviewService extends ReviewService {
  _FakeReviewService({this.storeOk = true});

  final bool storeOk;
  int storeCalls = 0;

  @override
  Future<bool> openStoreListing() async {
    storeCalls++;
    return storeOk;
  }
}

class _FakeFeedbackService extends FeedbackService {
  @override
  Future<String?> androidVersion() async => '14 (API 34)';
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'QR Kod Okuyucu',
      packageName: AppConfig.packageName,
      version: '1.2.0',
      buildNumber: '6',
      buildSignature: '',
    );
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    Locale locale = const Locale('tr'),
    _FakeUrlService? url,
    _FakeReviewService? review,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          urlServiceProvider.overrideWithValue(url ?? _FakeUrlService()),
          reviewServiceProvider.overrideWithValue(
            review ?? _FakeReviewService(),
          ),
          feedbackServiceProvider.overrideWithValue(_FakeFeedbackService()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsView(),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tapRow(WidgetTester tester, String key) async {
    final row = find.byKey(ValueKey(key), skipOffstage: false);
    await tester.ensureVisible(row);
    await tester.pump();
    await tester.tap(row);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Liste tembel kurulur; bütün satırlar kurulsun diye uzun ekran.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  void expectTexts(List<String> texts) {
    for (final t in texts) {
      expect(find.text(t, skipOffstage: false), findsOneWidget, reason: t);
    }
  }

  testWidgets('Settings sections and rows (TR)', (tester) async {
    useTallScreen(tester);
    await pumpSettings(tester);
    expectTexts([
      'Görünüm',
      'Tema',
      'Dil',
      'Destek',
      'Yardım',
      'Uygulamayı değerlendir',
      'Geri bildirim gönder',
      'Hakkında',
      'Gizlilik Politikası',
      'Sürüm',
    ]);
    expect(find.text('1.2.0 (6)', skipOffstage: false), findsOneWidget);
  });

  testWidgets('Settings sections and rows (EN)', (tester) async {
    useTallScreen(tester);
    await pumpSettings(tester, locale: const Locale('en'));
    expectTexts([
      'Appearance',
      'Theme',
      'Language',
      'Support',
      'Help',
      'Rate the app',
      'Send feedback',
      'About',
      'Privacy Policy',
      'Version',
    ]);
  });

  testWidgets('Help opens from Settings; walkthrough can be shown again', (
    tester,
  ) async {
    await pumpSettings(tester);
    await tapRow(tester, 'settings_help');

    expect(find.byType(HelpView), findsOneWidget);
    expect(find.text('Sık sorulan sorular'), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      expect(
        find.byKey(ValueKey('help_faq_$i'), skipOffstage: false),
        findsOneWidget,
      );
    }

    // Soruya dokununca cevap açılır.
    expect(find.textContaining('fener düğmesini'), findsNothing);
    await tester.tap(find.text('QR kodu nasıl taratırım?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('fener düğmesini'), findsOneWidget);

    await tapRow(tester, 'help_show_walkthrough');
    expect(find.byType(OnboardingView), findsOneWidget);
    expect(find.text('Saniyeler içinde tara'), findsOneWidget);

    // Bitirince Yardım'a geri dönülür.
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const ValueKey('onboarding_next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.byType(OnboardingView), findsNothing);
    expect(find.byType(HelpView), findsOneWidget);

    // Atla da geri döndürür.
    await tapRow(tester, 'help_show_walkthrough');
    await tester.tap(find.byKey(const ValueKey('onboarding_skip')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OnboardingView), findsNothing);
    expect(find.byType(HelpView), findsOneWidget);
  });

  testWidgets('Rate opens the store listing', (tester) async {
    final url = _FakeUrlService();
    final review = _FakeReviewService();
    await pumpSettings(tester, url: url, review: review);
    await tapRow(tester, 'settings_rate');
    expect(review.storeCalls, 1);
    expect(url.externals, isEmpty);
  });

  testWidgets('Rate falls back to the Play Store web page', (tester) async {
    final url = _FakeUrlService();
    final review = _FakeReviewService(storeOk: false);
    await pumpSettings(tester, url: url, review: review);
    await tapRow(tester, 'settings_rate');
    expect(url.externals, [
      'https://play.google.com/store/apps/details?id=com.safarahmancenkci.qrpro',
    ]);
  });

  testWidgets('Feedback opens a prefilled mailto', (tester) async {
    final url = _FakeUrlService();
    await pumpSettings(tester, url: url);
    await tapRow(tester, 'settings_feedback');

    expect(url.mailtos, hasLength(1));
    final uri = url.mailtos.single;
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'safacenkci@gmail.com');
    expect(
      uri.queryParameters['subject'],
      'QR Kod Okuyucu – geri bildirim (v1.2.0)',
    );
    final body = uri.queryParameters['body']!;
    expect(body, contains('Uygulama sürümü: 1.2.0 (6)'));
    expect(body, contains('Android sürümü: 14 (API 34)'));
    // Boşluklar "+" değil %20 olarak kodlanır.
    expect(uri.query, isNot(contains('+')));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('Without a mail app the address is shown with a copy action', (
    tester,
  ) async {
    final url = _FakeUrlService(mailOk: false);
    await pumpSettings(tester, url: url);
    await tapRow(tester, 'settings_feedback');

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.textContaining('safacenkci@gmail.com'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, 'Kopyala'), findsOneWidget);
  });

  test('Feedback mail in English', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final uri = FeedbackService.mailUri(
      l10n: l10n,
      version: '1.2.0',
      buildNumber: '6',
      androidVersion: '15 (API 35)',
    );
    expect(uri.toString(), startsWith('mailto:safacenkci@gmail.com?'));
    expect(
      uri.queryParameters['subject'],
      'QR Code Reader – feedback (v1.2.0)',
    );
    expect(uri.queryParameters['body'], contains('App version: 1.2.0 (6)'));
    expect(
      uri.queryParameters['body'],
      contains('Android version: 15 (API 35)'),
    );
  });

  testWidgets('iOS: rate row opens the App Store page', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      useTallScreen(tester);
      final url = _FakeUrlService();
      // Mağaza uygulaması açılamazsa web sayfasına düşülür.
      await pumpSettings(
        tester,
        url: url,
        review: _FakeReviewService(storeOk: false),
      );
      expect(
        find.text('App Store’da puan ver', skipOffstage: false),
        findsOneWidget,
      );
      await tapRow(tester, 'settings_rate');
      expect(url.externals, [
        'https://apps.apple.com/app/id${AppConfig.appStoreId}',
      ]);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('Store texts name the right store per platform', () {
    for (final code in ['tr', 'en']) {
      final l10n = lookupAppLocalizations(Locale(code));
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        for (final t in [
          l10n.storeUnavailableText,
          l10n.nothingToRestoreText,
          l10n.rateAppSubtitleText,
          l10n.storeOpenFailedText,
          l10n.helpRestoreAnswerText,
          l10n.helpWifiAnswerText,
        ]) {
          expect(t, isNot(contains('Google')), reason: t);
          expect(t, isNot(contains('Play')), reason: t);
          expect(t, isNot(contains('Android')), reason: t);
        }
        expect(l10n.rateAppSubtitleText, contains('App Store'));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
      expect(l10n.rateAppSubtitleText, contains('Google Play'));
    }
  });
}

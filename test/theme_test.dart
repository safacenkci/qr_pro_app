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
import 'package:qr_pro_app/viewmodels/theme_viewmodel.dart';
import 'package:qr_pro_app/widgets/theme_picker_sheet.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ThemeMode appThemeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  Future<void> pumpApp(WidgetTester tester, {AppThemeMode? saved}) async {
    tester.platformDispatcher.localesTestValue = [const Locale('tr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialOnboardingDoneProvider.overrideWithValue(true),
          if (saved != null) initialAppThemeModeProvider.overrideWithValue(saved),
        ],
        child: const QrProApp(),
      ),
    );
    await tester.pump();
  }

  test('Theme choice is persisted and restored', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(themeViewModelProvider.notifier);

    expect(container.read(themeViewModelProvider), AppThemeMode.system);
    expect(await ThemeViewModel.loadSaved(), AppThemeMode.system);

    await notifier.setMode(AppThemeMode.dark);
    expect(container.read(themeViewModelProvider), AppThemeMode.dark);
    expect(await ThemeViewModel.loadSaved(), AppThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_theme_v1'), 'dark');

    await notifier.setMode(AppThemeMode.light);
    expect(await ThemeViewModel.loadSaved(), AppThemeMode.light);

    await notifier.setMode(AppThemeMode.system);
    expect(await ThemeViewModel.loadSaved(), AppThemeMode.system);
    expect(prefs.containsKey('app_theme_v1'), isFalse);
  });

  test('Unknown saved value falls back to system', () {
    expect(AppThemeMode.fromCode('sepia'), AppThemeMode.system);
    expect(AppThemeMode.fromCode(null), AppThemeMode.system);
  });

  test('Light and dark themes share the brand and component themes', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.colorScheme.primary, AppTheme.seedColor);
    // Koyu temada yazı zeminden açık, yüzey koyu.
    expect(dark.colorScheme.surface.computeLuminance(), lessThan(0.1));
    expect(
      dark.colorScheme.onSurface.computeLuminance(),
      greaterThan(0.6),
    );
    // Bileşen ayarları her iki temada da var.
    for (final t in [light, dark]) {
      expect(t.navigationBarTheme.height, 68);
      expect(t.chipTheme.shape, isA<StadiumBorder>());
      expect(t.cardTheme.elevation, 0);
    }
  });

  testWidgets('MaterialApp uses the saved theme mode', (tester) async {
    await pumpApp(tester, saved: AppThemeMode.dark);
    expect(appThemeMode(tester), ThemeMode.dark);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.darkTheme?.brightness, Brightness.dark);
    expect(app.theme?.brightness, Brightness.light);
  });

  testWidgets('Default theme mode follows the system', (tester) async {
    await pumpApp(tester);
    expect(appThemeMode(tester), ThemeMode.system);
  });

  testWidgets('Theme sheet applies the choice immediately and saves it', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Ayarlar'),
      ),
    );
    await tester.pump();
    final row = find.byKey(const ValueKey('settings_theme'), skipOffstage: false);
    await tester.ensureVisible(row);
    await tester.pump();
    // Alt yazı mevcut seçimi gösterir.
    expect(
      find.descendant(of: row, matching: find.text('Sistem')),
      findsOneWidget,
    );
    await tester.tap(row);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ThemePickerSheet), findsOneWidget);
    // Üç telefon çizimi: Açık, Koyu ve iki yarıdan oluşan Sistem.
    expect(find.byType(PhoneMockup), findsNWidgets(4));
    expect(find.byType(Radio<AppThemeMode>), findsNWidgets(3));

    await tester.tap(find.byKey(const ValueKey('theme_option_dark')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(appThemeMode(tester), ThemeMode.dark);
    // Sayfa açık kalır; arkadaki uygulama canlı önizleme olur.
    expect(find.byType(ThemePickerSheet), findsOneWidget);
    expect(await ThemeViewModel.loadSaved(), AppThemeMode.dark);

    await tester.tap(find.byKey(const ValueKey('theme_option_light')));
    await tester.pump();
    expect(appThemeMode(tester), ThemeMode.light);

    await tester.tap(find.byTooltip('Kapat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('settings_theme')),
        matching: find.text('Açık'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('All tabs render in dark mode', (tester) async {
    await pumpApp(tester, saved: AppThemeMode.dark);
    for (final tab in ['Oluştur', 'Geçmiş', 'Ayarlar', 'Tara']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'sekme: $tab');
    }
    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('Theme sheet fits a small screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 960);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final hostKey = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(key: hostKey),
        ),
      ),
    );
    showThemePickerSheet(hostKey.currentContext!);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ThemePickerSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

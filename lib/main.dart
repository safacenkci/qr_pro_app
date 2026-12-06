// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/app_localizations.dart';
import 'utils/app_theme.dart';
import 'viewmodels/locale_viewmodel.dart';
import 'viewmodels/onboarding_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'views/home_view.dart';
import 'views/onboarding_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Dil, tema ve tanıtım bayrağı ilk kareden önce okunur: yanlış dil ya da
  // tema yanıp sönmez, tanıtım gerekmiyorsa doğrudan ana ekran açılır.
  final (language, themeMode, onboardingDone) = await (
    LocaleViewModel.loadSaved(),
    ThemeViewModel.loadSaved(),
    OnboardingViewModel.loadSaved(),
  ).wait;
  runApp(
    ProviderScope(
      overrides: [
        initialAppLanguageProvider.overrideWithValue(language),
        initialAppThemeModeProvider.overrideWithValue(themeMode),
        initialOnboardingDoneProvider.overrideWithValue(onboardingDone),
      ],
      child: const QrProApp(),
    ),
  );
}

class QrProApp extends ConsumerWidget {
  const QrProApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(localeViewModelProvider);
    final themeMode = ref.watch(themeViewModelProvider);
    final onboardingDone = ref.watch(onboardingViewModelProvider);

    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode.themeMode,
      // null: cihaz dili. Desteklenmeyen dillerde supportedLocales'in ilki
      // (en, bkz. l10n.yaml preferred-supported-locales) seçilir.
      locale: language.locale,
      // AppLocalizations + Material, Cupertino ve Widgets yerelleştirmeleri.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // İlk açılışta tanıtım ana ekrandan önce gösterilir; böylece kamera ve
      // izin isteği tanıtımın altında başlamaz. Bitince bayrak yazılır ve
      // home ana ekranla değişir.
      home: onboardingDone
          ? const HomeView()
          : OnboardingView(
              onFinished: () =>
                  ref.read(onboardingViewModelProvider.notifier).complete(),
            ),
    );
  }
}

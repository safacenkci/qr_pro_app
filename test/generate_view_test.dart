// Uygulama da material.dart kullanıyor; material_ui'ye geçiş ayrı iş.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qr_pro_app/l10n/app_localizations.dart';
import 'package:qr_pro_app/utils/app_theme.dart';
import 'package:qr_pro_app/viewmodels/generate_viewmodel.dart';
import 'package:qr_pro_app/views/generate_view.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
      'Oluştur: küçük ekranda klavye açıkken hiçbir türde taşma olmaz',
      (tester) async {
    // 320 × 568 dp (küçük telefon), klavye 260 dp.
    tester.view.physicalSize = const Size(960, 1704);
    tester.view.devicePixelRatio = 3;
    tester.view.viewInsets = const FakeViewPadding(bottom: 780);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const GenerateView(),
        ),
      ),
    );
    await tester.pump();

    // Önizleme kartı, Paylaş ve Galeriye kaydet düğmeleri en üstte.
    expect(
      find.byKey(const ValueKey('generate_preview_card'), skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Paylaş', skipOffstage: false), findsOneWidget);
    expect(
      find.text('Galeriye kaydet', skipOffstage: false),
      findsOneWidget,
    );

    for (final type in GenerateType.values) {
      // Tür satırı önizlemenin altında; liste önbelleğinde kurulu ama ekran
      // dışında olabilir.
      final chip = find.byKey(
        ValueKey('generate_type_${type.name}'),
        skipOffstage: false,
      );
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tür: ${type.name}');

      // Formdaki ilk alana yaz: alan görünür olmalı, taşma olmamalı.
      final field = find.byType(TextField).first;
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, '+905551234567');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tür: ${type.name}');
    }
  });
}

// Uygulama da material.dart kullanıyor; material_ui'ye geçiş ayrı iş.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qr_pro_app/l10n/app_localizations.dart';
import 'package:qr_pro_app/models/history_item.dart';
import 'package:qr_pro_app/utils/app_theme.dart';
import 'package:qr_pro_app/views/history_view.dart';

void main() {
  Future<void> pump(WidgetTester tester, List<HistoryItem> items) async {
    SharedPreferences.setMockInitialValues({
      if (items.isNotEmpty) 'history_items_v1': HistoryItem.encodeList(items),
    });
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HistoryView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('boş geçmiş: simge ve açıklama', (tester) async {
    await pump(tester, const []);
    expect(find.byKey(const ValueKey('history_empty')), findsOneWidget);
    expect(find.text('Henüz bir geçmiş yok.'), findsOneWidget);
    expect(
      find.text('Taradığın ve oluşturduğun QR kodlar burada listelenir.'),
      findsOneWidget,
    );
  });

  testWidgets('kayıtlar Bugün / Dün / Daha eski diye gruplanır; süzgeç',
      (tester) async {
    final now = DateTime.now();
    await pump(tester, [
      HistoryItem(
        id: '1',
        type: HistoryItemType.scanned,
        value: 'https://example.com',
        createdAt: now,
      ),
      HistoryItem(
        id: '2',
        type: HistoryItemType.generated,
        value: 'Merhaba',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      HistoryItem(
        id: '3',
        type: HistoryItemType.scanned,
        value: 'tel:+905551234567',
        createdAt: now.subtract(const Duration(days: 30)),
      ),
    ]);

    expect(find.text('Bugün'), findsOneWidget);
    expect(find.text('Dün'), findsOneWidget);
    expect(find.text('Daha eski'), findsOneWidget);
    expect(find.text('https://example.com'), findsOneWidget);
    expect(find.text('Merhaba'), findsOneWidget);
    // Telefon içeriği okunur başlıkla.
    expect(find.text('+905551234567'), findsOneWidget);

    // Taranan süzgeci: oluşturulan kayıt ve boş kalan "Dün" grubu gizlenir.
    await tester.tap(find.byKey(const ValueKey('history_filter_scanned')));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba'), findsNothing);
    expect(find.text('Dün'), findsNothing);
    expect(find.text('Bugün'), findsOneWidget);

    // Arama: eşleşme yoksa boş durum.
    await tester.enterText(
      find.byKey(const ValueKey('history_search')),
      'bulunmayan',
    );
    await tester.pumpAndSettle();
    expect(find.text('Eşleşen kayıt yok.'), findsOneWidget);
  });

  testWidgets('kaydırarak silme kayıtı kaldırır', (tester) async {
    await pump(tester, [
      HistoryItem(
        id: '1',
        type: HistoryItemType.scanned,
        value: 'Silinecek',
        createdAt: DateTime.now(),
      ),
      HistoryItem(
        id: '2',
        type: HistoryItemType.scanned,
        value: 'Kalacak',
        createdAt: DateTime.now(),
      ),
    ]);
    await tester.drag(find.text('Silinecek'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Silinecek'), findsNothing);
    expect(find.text('Kalacak'), findsOneWidget);
  });
}

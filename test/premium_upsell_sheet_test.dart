// Uygulama da material.dart kullanıyor; material_ui'ye geçiş ayrı iş.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'package:qr_pro_app/l10n/app_localizations.dart';
import 'package:qr_pro_app/services/premium_service.dart';
import 'package:qr_pro_app/widgets/premium_upsell_sheet.dart';

/// Mağazaya gitmeyen sahte servis: fiyatı (varsa) verir, çağrıları sayar.
class _FakePremium extends PremiumService {
  _FakePremium(this.price);

  final String? price;
  int buyCalls = 0;
  int restoreCalls = 0;

  @override
  PremiumState build() => PremiumState(
        product: price == null
            ? null
            : ProductDetails(
                id: 'premium',
                title: 'Premium',
                description: '',
                price: price!,
                rawPrice: 149.99,
                currencyCode: 'TRY',
              ),
      );

  @override
  Future<void> buy() async => buyCalls++;

  @override
  Future<void> restore() async => restoreCalls++;
}

void main() {
  final hostKey = GlobalKey();

  Future<_FakePremium> open(WidgetTester tester, {String? price}) async {
    final fake = _FakePremium(price);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [premiumProvider.overrideWith(() => fake)],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(key: hostKey),
        ),
      ),
    );
    showPremiumUpsell(
      hostKey.currentContext!,
      title: 'Toplu Tarama (Premium)',
      description: 'Açıklama',
    );
    await tester.pumpAndSettle();
    return fake;
  }

  testWidgets('fayda listesi, mağaza fiyatı ve tek seferlik notu',
      (tester) async {
    await open(tester, price: '₺149,99');
    expect(find.text('Toplu Tarama (Premium)'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(4));
    expect(find.text('₺149,99'), findsOneWidget);
    expect(find.text('Tek seferlik ödeme, abonelik yok.'), findsOneWidget);
  });

  testWidgets('fiyat bilinmiyorsa fiyat gösterilmez', (tester) async {
    await open(tester);
    expect(find.textContaining('₺'), findsNothing);
    expect(find.text('Tek seferlik ödeme, abonelik yok.'), findsOneWidget);
  });

  testWidgets('Premium Al sayfayı kapatıp satın almayı başlatır',
      (tester) async {
    final fake = await open(tester);
    await tester.tap(find.byKey(const ValueKey('premium_buy')));
    await tester.pumpAndSettle();
    expect(fake.buyCalls, 1);
    expect(find.byType(PremiumUpsellSheet), findsNothing);
  });

  testWidgets('Satın Alımı Geri Yükle geri yüklemeyi başlatır',
      (tester) async {
    final fake = await open(tester);
    await tester.tap(find.byKey(const ValueKey('premium_restore')));
    await tester.pumpAndSettle();
    expect(fake.restoreCalls, 1);
    expect(fake.buyCalls, 0);
  });
}

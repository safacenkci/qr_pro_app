// Uygulama da material.dart kullanıyor; material_ui'ye geçiş ayrı iş.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qr_pro_app/l10n/app_localizations.dart';
import 'package:qr_pro_app/services/url_service.dart';
import 'package:qr_pro_app/utils/qr_content.dart';
import 'package:qr_pro_app/utils/wifi_qr.dart';
import 'package:qr_pro_app/widgets/scan_result_sheet.dart';

/// Sistem uygulaması açamayan (ör. arama uygulaması olmayan tablet) sahte
/// servis; çağrıları kaydeder.
class _FakeUrlService extends UrlService {
  _FakeUrlService({this.ok = false});

  final bool ok;
  final calls = <String>[];

  @override
  Future<bool> dial(QrPhone phone) async {
    calls.add(phone.dialUri.toString());
    return ok;
  }

  @override
  Future<bool> composeEmail(QrEmail email) async {
    calls.add(email.composeUri.toString());
    return ok;
  }

  @override
  Future<bool> composeSms(QrSms sms) async {
    calls.add(sms.composeUri.toString());
    return ok;
  }

  @override
  Future<bool> openExternal(String url) async {
    calls.add(url);
    return ok;
  }
}

void main() {
  final hostKey = GlobalKey();

  Future<_FakeUrlService> open(
    WidgetTester tester,
    String value, {
    bool ok = false,
    ValueChanged<WifiQrData>? onConnectWifi,
  }) async {
    final url = _FakeUrlService(ok: ok);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [urlServiceProvider.overrideWithValue(url)],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(key: hostKey),
        ),
      ),
    );
    showModalBottomSheet<void>(
      context: hostKey.currentContext!,
      isScrollControlled: true,
      builder: (_) => ScanResultSheet(
        value: value,
        onConnectWifi: onConnectWifi ?? (_) {},
        onShareWifi: (_, _) async => true,
      ),
    );
    await tester.pumpAndSettle();
    return url;
  }

  Finder primary() => find.byKey(const ValueKey('scan_result_primary'));

  String primaryLabel(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(of: primary(), matching: find.byType(Text)),
      )
      .data!;

  testWidgets('telefon: Ara açılamazsa hata sayfanın içinde görünür',
      (tester) async {
    final url = await open(tester, 'tel:+905551234567');

    expect(find.text('Telefon'), findsWidgets);
    expect(primaryLabel(tester), 'Ara');
    expect(find.byKey(const ValueKey('scan_result_error')), findsNothing);

    await tester.tap(primary());
    await tester.pumpAndSettle();

    expect(url.calls, ['tel:+905551234567']);
    // Hata alt sayfanın içinde (SnackBar sayfanın arkasında kalırdı).
    final error = find.byKey(const ValueKey('scan_result_error'));
    expect(error, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ScanResultSheet),
        matching: find.text('Bunu açabilecek bir uygulama bulunamadı.'),
      ),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('e-posta: E-posta yaz birincil; açılırsa hata yok',
      (tester) async {
    final url = await open(tester, 'mailto:ali@example.com', ok: true);
    expect(primaryLabel(tester), 'E-posta yaz');
    await tester.tap(primary());
    await tester.pumpAndSettle();
    expect(url.calls, ['mailto:ali@example.com']);
    expect(find.byKey(const ValueKey('scan_result_error')), findsNothing);
  });

  testWidgets('SMS: SMS gönder birincil', (tester) async {
    final url = await open(tester, 'SMSTO:+905551234567:Merhaba', ok: true);
    expect(primaryLabel(tester), 'SMS gönder');
    await tester.tap(primary());
    await tester.pumpAndSettle();
    expect(url.calls.single, startsWith('sms:+905551234567'));
  });

  testWidgets('bağlantı: Aç birincil; açılamazsa hata; Kopyala ve Paylaş',
      (tester) async {
    final url = await open(tester, 'https://example.com/menu');

    expect(find.text('Bağlantı'), findsOneWidget);
    expect(primaryLabel(tester), 'Aç');
    expect(find.text('Kopyala'), findsOneWidget);
    expect(find.text('Paylaş'), findsOneWidget);

    await tester.tap(primary());
    await tester.pumpAndSettle();
    expect(url.calls, ['https://example.com/menu']);
    expect(find.text('Link açılamadı'), findsOneWidget);
  });

  testWidgets('kişi kartı: Ara birincil, E-posta yaz ikincil', (tester) async {
    await open(
      tester,
      'BEGIN:VCARD\nVERSION:3.0\nFN:Ayşe Yılmaz\n'
      'TEL:+90 555 111 22 33\nEMAIL:ayse@example.com\nEND:VCARD',
    );
    expect(find.text('Kişi kartı'), findsOneWidget);
    expect(primaryLabel(tester), 'Ara');
    // Satırdaki simge düğmesi değil, ikincil hap düğme.
    expect(
      find.widgetWithText(FilledButton, 'E-posta yaz'),
      findsOneWidget,
    );
  });

  testWidgets('Wi‑Fi: Bağlan sayfayı kapatır ve bağlanmayı başlatır',
      (tester) async {
    WifiQrData? connected;
    await open(
      tester,
      'WIFI:T:WPA;S:Ev Ağı;P:12345678;;',
      onConnectWifi: (w) => connected = w,
    );
    expect(find.text('Ev Ağı'), findsOneWidget);
    // Parola gösterilmez.
    expect(find.textContaining('12345678'), findsNothing);

    await tester.tap(primary());
    await tester.pumpAndSettle();
    expect(connected?.ssid, 'Ev Ağı');
    expect(find.byType(ScanResultSheet), findsNothing);
  });

  testWidgets('düz metin: Kopyala birincil; Yeniden tara sayfayı kapatır',
      (tester) async {
    await open(tester, 'Merhaba Dünya');
    expect(find.text('Metin'), findsOneWidget);
    expect(primaryLabel(tester), 'Kopyala');

    await tester.tap(find.byKey(const ValueKey('scan_result_again')));
    await tester.pumpAndSettle();
    expect(find.byType(ScanResultSheet), findsNothing);
  });
}

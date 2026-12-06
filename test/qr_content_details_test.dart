// Uygulama da material.dart kullanıyor; material_ui'ye geçiş ayrı iş.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qr_pro_app/l10n/app_localizations.dart';
import 'package:qr_pro_app/utils/qr_content.dart';
import 'package:qr_pro_app/widgets/qr_content_details.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    QrContent content, {
    ValueChanged<QrPhone>? onDial,
    ValueChanged<QrEmail>? onEmail,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: QrContentDetails(
            content: content,
            onDial: onDial ?? (_) {},
            onEmail: onEmail ?? (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('kişi kartı: alanlar okunur, her alana kopyala, ara/e-posta',
      (tester) async {
    QrPhone? dialed;
    QrEmail? emailed;
    final content = QrContent.parse(
      'BEGIN:VCARD\nVERSION:3.0\nFN:Ayşe Yılmaz\nORG:Örnek\n'
      'TEL:+90 555 111 22 33\nTEL:112\nEMAIL:ayse@example.com\nEND:VCARD',
    )!;
    await pump(
      tester,
      content,
      onDial: (p) => dialed = p,
      onEmail: (e) => emailed = e,
    );

    expect(find.text('Ayşe Yılmaz'), findsOneWidget);
    expect(find.text('Örnek'), findsOneWidget);
    expect(find.text('+90 555 111 22 33'), findsOneWidget);
    expect(find.text('ayse@example.com'), findsOneWidget);
    expect(find.text('Ad soyad'), findsOneWidget);
    expect(find.text('Telefon'), findsNWidgets(2));
    // 5 alan, her birinde kopyala.
    expect(find.byIcon(Icons.copy), findsNWidgets(5));

    await tester.tap(find.byIcon(Icons.call_outlined).last);
    expect(dialed?.dialUri.toString(), 'tel:112');
    await tester.tap(find.byIcon(Icons.email_outlined));
    expect(emailed?.composeUri.toString(), 'mailto:ayse@example.com');
  });

  testWidgets('SMS: numara ve mesaj gösterilir', (tester) async {
    await pump(tester, QrContent.parse('SMSTO:+905551234567:Merhaba')!);
    expect(find.text('+905551234567'), findsOneWidget);
    expect(find.text('Merhaba'), findsOneWidget);
    expect(find.text('Mesaj'), findsOneWidget);
  });
}

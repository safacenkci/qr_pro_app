import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';

import 'package:qr_pro_app/models/history_item.dart';
import 'package:qr_pro_app/services/export_service.dart';
import 'package:qr_pro_app/utils/safe_url.dart';
import 'package:qr_pro_app/utils/validators.dart';
import 'package:qr_pro_app/utils/wifi_qr.dart';
import 'package:qr_pro_app/viewmodels/generate_viewmodel.dart';

void main() {
  group('SafeUrl', () {
    test('http ve https adreslerini açar', () {
      expect(SafeUrl.parse('https://example.com/a?b=1').toString(),
          'https://example.com/a?b=1');
      expect(SafeUrl.parse('HTTP://Example.com')?.scheme, 'http');
    });

    test('şemasız alan adına https ekler', () {
      expect(SafeUrl.parse('www.example.com/yol').toString(),
          'https://www.example.com/yol');
      expect(SafeUrl.parse('  example.com  ').toString(), 'https://example.com');
    });

    test('tehlikeli şemaları reddeder', () {
      for (final raw in [
        'javascript:alert(1)',
        'JavaScript:alert(1)',
        'intent://scan/#Intent;scheme=zxing;package=com.x;end',
        'file:///data/data/com.safarahmancenkci.qrpro/shared_prefs/x.xml',
        'content://com.android.contacts/contacts',
        'data:text/html,<script>alert(1)</script>',
        'tel:+905550000000',
        'sms:123',
        'market://details?id=com.x',
        'WIFI:T:WPA;S:ag;P:parola;;',
        'http:///yol',
        'https:',
        'düz metin',
        '',
      ]) {
        expect(SafeUrl.parse(raw), isNull, reason: raw);
        expect(Validators.looksLikeUrl(raw), isFalse, reason: raw);
      }
    });

    test('http ve kullanıcı bilgili adreslerde uyarı verir', () {
      final http = SafeUrl.warningsFor('http://example.com')!;
      expect(http.insecure, isTrue);
      expect(http.hasUserInfo, isFalse);

      final trick = SafeUrl.warningsFor('https://bank.com@kotu.site/giris')!;
      expect(trick.insecure, isFalse);
      expect(trick.hasUserInfo, isTrue);
      expect(trick.host, 'kotu.site');

      expect(SafeUrl.warningsFor('javascript:alert(1)'), isNull);
    });
  });

  group('WifiQr', () {
    test('kaçışlı alanları bir kez çözer', () {
      final data = WifiQr.parse(r'WIFI:T:WPA;S:ev\;ağı;P:a\\b\:c\,d\"e;H:true;;')!;
      expect(data.ssid, 'ev;ağı');
      expect(data.password, r'a\b:c,d"e');
      expect(data.hidden, isTrue);
      expect(data.auth, 'WPA');
    });

    test('üretilen Wi-Fi QR ayrıştırınca aynı değerleri verir', () {
      const ssid = r'Ağ; "Ev": \1,2';
      const pass = r'p\\a;s:s,"w\';
      final state = const GenerateState(
        type: GenerateType.wifi,
        qrColor: Color(0xFF000000),
        text: '',
        url: '',
        wifiSsid: ssid,
        wifiPassword: pass,
        wifiAuth: WifiAuth.wpa,
      );
      final data = WifiQr.parse(state.data)!;
      expect(data.ssid, ssid);
      expect(data.password, pass);
    });

    test('bozuk ve aşırı uzun girdide çökmez', () {
      expect(WifiQr.parse('WIFI:'), isNull);
      expect(WifiQr.parse(r'WIFI:S:\'), isNull);
      expect(WifiQr.parse('WIFI:;;;:::\\\\\\'), isNull);
      final long = 'WIFI:S:${'x' * 100000};P:${r'\;' * 50000};;';
      final data = WifiQr.parse(long)!;
      expect(data.ssid.length, 100000);
      expect(data.password, ';' * 50000);
    });
  });

  group('CSV dışa aktarma', () {
    test('formül başlatan hücreleri kaçırır', () {
      for (final v in ['=1+1', '+90', '-2', '@SUM(A1)', '\tx', '\rx']) {
        expect(ExportService.escapeCsvFormula(v), "'$v", reason: v);
      }
      expect(ExportService.escapeCsvFormula('https://a.b'), 'https://a.b');
      expect(ExportService.escapeCsvFormula(''), '');
    });

    test('CSV satırlarında değer kaçırılır, diğer sütunlar korunur', () {
      final csv = ExportService.buildCsv([
        HistoryItem(
          id: 'id1',
          type: HistoryItemType.scanned,
          value: '=HYPERLINK("http://kotu.site","tikla")',
          createdAt: DateTime.utc(2026, 1, 2),
        ),
      ]);
      expect(csv, contains("'=HYPERLINK"));
      expect(csv, contains('id1'));
      expect(csv, contains('2026-01-02T00:00:00.000Z'));
    });
  });
}

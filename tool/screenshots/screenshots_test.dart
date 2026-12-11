// App Store ekran görüntüsü üreteci (iPhone 6.9": 1320 x 2868 piksel).
//
// Çalıştırma (depo kökünden):
//   flutter test tool/screenshots
// Doğrulama (boyut ve renk kipi):
//   python tool/screenshots/verify_screenshots.py
//
// Çıktılar:
//   store/screenshots_ios/tr/01_scan.png … 05_settings.png
//   store/screenshots_ios/en/01_scan.png … 05_settings.png
//   store/iap_review_premium.png  (Premium satın alma sayfası, İngilizce)
//
// Nasıl çalışır: Uygulamanın GERÇEK ekranları (QrProApp → HomeView) widget
// testi ortamında iOS platformuyla (debugDefaultTargetPlatformOverride =
// TargetPlatform.iOS, TargetPlatformVariant ile) çizilir; mantıksal ekran
// 440 x 956, piksel oranı 3, üstte 62 / altta 34 güvenli alan. Görüntü
// RepaintBoundary.toImage ile alınır, alfa kanalı atılıp RGB PNG yazılır.
//
// - Yazılar: Flutter SDK'daki Roboto ve MaterialIcons fontları yüklenir;
//   Roboto, temanın iOS'ta kullandığı aile adlarına (CupertinoSystemText,
//   CupertinoSystemDisplay, .AppleSystemUIFont) da kaydedilir.
// - Kamera: mobile_scanner'ın platform arayüzü sahte bir uygulamayla
//   değiştirilir; kamera görüntüsü yerine masadaki bir QR kart sahnesi çizilir.
// - Veriler: premium durumu ve oluşturma ekranı provider override ile,
//   geçmiş SharedPreferences sahte değerleriyle verilir. Adresler
//   example.com (RFC 2606, ayrılmış alan adı); telefon numarası yok.
//
// Bu dosya test/ dışında durur: `flutter test` (argümansız) onu çalıştırmaz.

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

// Uygulama da material.dart kullanıyor; material_ui'ye geçiş ayrı iş.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qr_pro_app/main.dart';
import 'package:qr_pro_app/models/history_item.dart';
import 'package:qr_pro_app/services/premium_service.dart';
import 'package:qr_pro_app/utils/qr_content.dart';
import 'package:qr_pro_app/viewmodels/generate_viewmodel.dart';
import 'package:qr_pro_app/viewmodels/locale_viewmodel.dart';
import 'package:qr_pro_app/viewmodels/navigation_viewmodel.dart';
import 'package:qr_pro_app/viewmodels/onboarding_viewmodel.dart';
import 'package:qr_pro_app/viewmodels/scan_viewmodel.dart';
import 'package:qr_pro_app/viewmodels/theme_viewmodel.dart';
import 'package:qr_pro_app/views/home_view.dart';

// ---------------------------------------------------------------------------
// Cihaz
// ---------------------------------------------------------------------------

const _logicalSize = Size(440, 956);
const _pixelRatio = 3.0;
const _safeTop = 62.0;
const _safeBottom = 34.0;
const _outWidth = 1320;
const _outHeight = 2868;

final _ios = TargetPlatformVariant.only(TargetPlatform.iOS);
final _captureKey = GlobalKey();

// ---------------------------------------------------------------------------
// Örnek veriler (dile göre)
// ---------------------------------------------------------------------------

class _Samples {
  const _Samples({
    required this.language,
    required this.wifiResult,
    required this.generateUrl,
    required this.history,
  });

  final AppLanguage language;

  /// Sonuç sayfasında gösterilen Wi‑Fi QR içeriği.
  final String wifiResult;
  final String generateUrl;
  final List<HistoryItem> Function(DateTime today) history;
}

HistoryItem _item(String id, HistoryItemType type, String value, DateTime at) =>
    HistoryItem(id: id, type: type, value: value, createdAt: at);

final _tr = _Samples(
  language: AppLanguage.tr,
  wifiResult: 'WIFI:T:WPA;S:Kafe_Misafir;P:misafir2026;H:false;;',
  generateUrl: 'https://example.com',
  history: (d) => [
    _item(
      '1',
      HistoryItemType.scanned,
      'https://example.com/menu',
      d.add(const Duration(hours: 13, minutes: 42)),
    ),
    _item(
      '2',
      HistoryItemType.generated,
      'WIFI:T:WPA;S:Ev_Agi;P:ornekparola;H:false;;',
      d.add(const Duration(hours: 11, minutes: 20)),
    ),
    _item(
      '3',
      HistoryItemType.scanned,
      QrPayload.email(address: 'destek@example.com', subject: 'Sipariş durumu'),
      d.add(const Duration(hours: 9, minutes: 5)),
    ),
    _item(
      '4',
      HistoryItemType.generated,
      QrPayload.vcard(
        name: 'Ayşe Yılmaz',
        email: 'ayse@example.com',
        organization: 'Örnek Tasarım',
      ),
      d.subtract(const Duration(hours: 5, minutes: 30)),
    ),
    _item(
      '5',
      HistoryItemType.scanned,
      'İndirim kodu: YAZ2026',
      d.subtract(const Duration(hours: 11, minutes: 45)),
    ),
    _item(
      '6',
      HistoryItemType.scanned,
      'https://example.com/etkinlik',
      d.subtract(const Duration(days: 3, hours: 4)),
    ),
    _item(
      '7',
      HistoryItemType.generated,
      'https://example.com/kayit',
      d.subtract(const Duration(days: 6, hours: 7)),
    ),
  ],
);

final _en = _Samples(
  language: AppLanguage.en,
  wifiResult: 'WIFI:T:WPA;S:Cafe_Guest;P:guest2026;H:false;;',
  generateUrl: 'https://example.com',
  history: (d) => [
    _item(
      '1',
      HistoryItemType.scanned,
      'https://example.com/menu',
      d.add(const Duration(hours: 13, minutes: 42)),
    ),
    _item(
      '2',
      HistoryItemType.generated,
      'WIFI:T:WPA;S:Home_Network;P:samplepass;H:false;;',
      d.add(const Duration(hours: 11, minutes: 20)),
    ),
    _item(
      '3',
      HistoryItemType.scanned,
      QrPayload.email(address: 'support@example.com', subject: 'Order status'),
      d.add(const Duration(hours: 9, minutes: 5)),
    ),
    _item(
      '4',
      HistoryItemType.generated,
      QrPayload.vcard(
        name: 'Alex Morgan',
        email: 'alex@example.com',
        organization: 'Example Studio',
      ),
      d.subtract(const Duration(hours: 5, minutes: 30)),
    ),
    _item(
      '5',
      HistoryItemType.scanned,
      'Discount code: SUMMER2026',
      d.subtract(const Duration(hours: 11, minutes: 45)),
    ),
    _item(
      '6',
      HistoryItemType.scanned,
      'https://example.com/events',
      d.subtract(const Duration(days: 3, hours: 4)),
    ),
    _item(
      '7',
      HistoryItemType.generated,
      'https://example.com/signup',
      d.subtract(const Duration(days: 6, hours: 7)),
    ),
  ],
);

// ---------------------------------------------------------------------------
// Sahte servisler
// ---------------------------------------------------------------------------

/// Mağazaya gitmeyen premium servisi. Fiyat verilmez: App Store fiyatı
/// bilinmediği için uydurulmaz (uygulama da fiyat yokken yalnızca "tek
/// seferlik ödeme" notunu gösterir).
class _FakePremium extends PremiumService {
  _FakePremium({required this.isPremium});

  final bool isPremium;

  @override
  PremiumState build() =>
      PremiumState(isPremium: isPremium, storeAvailable: true, product: null);

  @override
  Future<void> buy() async {}

  @override
  Future<void> restore() async {}
}

/// Oluşturma ekranı: URL, çivit renk ve logo seçili.
class _FakeGenerate extends GenerateViewModel {
  _FakeGenerate({required this.url, this.color, this.logoPath});

  final String url;
  final Color? color;
  final String? logoPath;

  @override
  GenerateState build() => GenerateState(
    type: GenerateType.url,
    qrColor: color ?? Colors.black,
    text: '',
    url: url,
    wifiSsid: '',
    wifiPassword: '',
    wifiAuth: WifiAuth.wpa,
    logoPath: logoPath,
  );
}

/// Kamerasız mobile_scanner: kamera görüntüsü yerine [_CameraScene] çizer.
class _FakeScannerPlatform extends MobileScannerPlatform {
  _FakeScannerPlatform(this.qrData);

  final String qrData;

  @override
  Stream<BarcodeCapture?> get barcodesStream => const Stream.empty();

  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();

  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();

  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async =>
      const MobileScannerViewAttributes(
        cameraDirection: CameraFacing.back,
        currentTorchMode: TorchState.off,
        size: _logicalSize,
        numberOfCameras: 1,
      );

  @override
  Widget buildCameraView() => _CameraScene(qrData: qrData);

  @override
  Future<void> updateScanWindow(Rect? window) async {}

  @override
  Future<void> setFocusPoint(Offset position) async {}

  @override
  Future<void> resetZoomScale() async {}

  @override
  Future<void> setZoomScale(double zoomScale) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> toggleTorch() async {}

  @override
  Future<void> dispose() async {}
}

/// "Kamera görüntüsü": ahşap masa üstünde, Wi‑Fi QR'ı basılı beyaz bir kart
/// (2. görüntüdeki sonuç bu QR'ın içeriğidir). Kart,
/// tarama ekranındaki kesiğin (ScannerOverlayPainter.windowFor) ortasına
/// denk gelir.
class _CameraScene extends StatelessWidget {
  const _CameraScene({required this.qrData});

  final String qrData;

  @override
  Widget build(BuildContext context) {
    // Kesiğin merkezi: genişliğin yarısı, yüksekliğin %44'ü.
    const center = Offset(220, 956 * 0.44);
    const cardWidth = 212.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Masa: sıcak tonlu ahşap.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF9C8068), Color(0xFF7A5C45), Color(0xFF5A402F)],
            ),
          ),
        ),
        // Odak dışı arka plan: bulanık ışık ve bitki lekeleri.
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Stack(
            children: [
              _blob(const Offset(60, 90), 170, const Color(0xFFEFD9B4)),
              _blob(const Offset(380, 140), 150, const Color(0xFF6E8B5A)),
              _blob(const Offset(400, 700), 190, const Color(0xFF3F2B1F)),
              _blob(const Offset(30, 820), 160, const Color(0xFFB98B62)),
            ],
          ),
        ),
        // Ahşap damarları.
        CustomPaint(painter: _WoodGrainPainter()),
        // Kartın gölgesi ve kendisi.
        Positioned(
          left: center.dx - cardWidth / 2,
          top: center.dy - 128,
          width: cardWidth,
          child: Transform.rotate(
            angle: -0.05,
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF8F4),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 22,
                    offset: Offset(6, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  QrImageView(
                    data: qrData,
                    size: 176,
                    padding: EdgeInsets.zero,
                    backgroundColor: const Color(0xFFFAF8F4),
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFF1F2937),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Kartın altında basılı Wi‑Fi simgesi ve yazıyı
                  // andıran çizgi.
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi,
                        size: 22,
                        color: Color(0xFF1F2937),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        height: 8,
                        width: 92,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6D0C6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        // Hafif köşe kararması (kamera vinyeti).
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 1.0,
              colors: [Color(0x00000000), Color(0x55000000)],
              stops: [0.6, 1.0],
            ),
          ),
        ),
      ],
    );
  }

  static Widget _blob(Offset c, double r, Color color) => Positioned(
    left: c.dx - r,
    top: c.dy - r,
    width: r * 2,
    height: r * 2,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

class _WoodGrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0x1A2B1A10);
    for (var i = 0; i < 26; i++) {
      final y = size.height * 0.30 + i * 26.0;
      final path = Path()..moveTo(-20, y);
      for (var x = 0.0; x <= size.width + 40; x += 40) {
        final wave = ((i * 7 + x / 40) % 5 - 2.5) * 1.6;
        path.lineTo(x, y + wave + x * 0.06);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_WoodGrainPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// iOS durum çubuğu (9:41, tam sinyal, Wi‑Fi, dolu pil)
// ---------------------------------------------------------------------------

class _IosStatusBar extends StatelessWidget {
  const _IosStatusBar({required this.light});

  /// Koyu zemin üstünde beyaz çizim.
  final bool light;

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : Colors.black;
    return IgnorePointer(
      child: SizedBox(
        height: _safeTop,
        child: Row(
          children: [
            SizedBox(
              width: 150,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '9:41',
                    style: TextStyle(
                      fontFamily: 'CupertinoSystemText',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: color,
                      decoration: TextDecoration.none,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 150,
              height: _safeTop,
              child: CustomPaint(painter: _StatusIconsPainter(color)),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusIconsPainter extends CustomPainter {
  _StatusIconsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    final cy = size.height / 2 + 2;

    // Sağdan sola: pil, Wi‑Fi, sinyal. Grubun ortası alanın ortasında.
    const batteryW = 27.0, batteryH = 13.0, gap = 7.0;
    const wifiW = 17.0, signalW = 18.0;
    const total = signalW + gap + wifiW + gap + batteryW + 2.5;
    var x = (size.width - total) / 2;

    // Sinyal: dört dolu çubuk.
    const barW = 3.2, barGap = 1.75;
    const heights = [4.5, 7.0, 9.5, 12.0];
    for (var i = 0; i < 4; i++) {
      final h = heights[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + i * (barW + barGap), cy + 6 - h, barW, h),
          const Radius.circular(1),
        ),
        fill,
      );
    }
    x += signalW + gap;

    // Wi‑Fi: tabanı aşağıda olan üç yay + nokta.
    final wifiCenter = Offset(x + wifiW / 2, cy + 6);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (final r in [12.0, 8.0]) {
      canvas.drawArc(
        Rect.fromCircle(center: wifiCenter, radius: r),
        -2.35,
        1.57,
        false,
        stroke,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(wifiCenter.dx, wifiCenter.dy)
        ..arcTo(
          Rect.fromCircle(center: wifiCenter, radius: 4.6),
          -2.35,
          1.57,
          false,
        )
        ..close(),
      fill,
    );
    x += wifiW + gap;

    // Pil: ince çerçeve, dolu iç, sağda küçük uç.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, cy - batteryH / 2, batteryW, batteryH),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..color = color.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.drawRRect(body.deflate(2), fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + batteryW + 1, cy - 2.2, 1.6, 4.4),
        const Radius.circular(1),
      ),
      Paint()..color = color.withValues(alpha: 0.4),
    );
  }

  @override
  bool shouldRepaint(_StatusIconsPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Fontlar
// ---------------------------------------------------------------------------

/// Flutter SDK'nın material_fonts klasörü. flutter_tester, SDK'nın
/// bin/cache/artifacts/engine/... altında çalışır; oradan yukarı çıkılır.
Directory _materialFontsDir() {
  final candidates = <Directory>[];
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    candidates.add(Directory('$root/bin/cache/artifacts/material_fonts'));
  }
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    candidates.add(Directory('${dir.path}/material_fonts'));
    candidates.add(Directory('${dir.path}/artifacts/material_fonts'));
    dir = dir.parent;
  }
  for (final d in candidates) {
    if (File('${d.path}/roboto-regular.ttf').existsSync()) return d;
  }
  throw StateError(
    'Flutter SDK material_fonts bulunamadı (FLUTTER_ROOT tanımlayın).',
  );
}

Future<void> _loadFonts() async {
  final dir = _materialFontsDir();
  ByteData read(String name) =>
      ByteData.sublistView(File('${dir.path}/$name').readAsBytesSync());

  const roboto = [
    'roboto-thin.ttf',
    'roboto-light.ttf',
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
    'roboto-italic.ttf',
  ];
  // Temanın iOS'ta kullandığı aileler (Typography.blackCupertino /
  // whiteCupertino) ve Material'in kendi ailesi.
  const families = [
    'Roboto',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    '.AppleSystemUIFont',
  ];
  for (final family in families) {
    final loader = FontLoader(family);
    for (final f in roboto) {
      loader.addFont(Future.value(read(f)));
    }
    await loader.load();
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(read('materialicons-regular.otf')));
  await icons.load();
}

// ---------------------------------------------------------------------------
// PNG (RGB, alfa yok)
// ---------------------------------------------------------------------------

final _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

List<int> _chunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  final len = ByteData(4)..setUint32(0, data.length);
  final crc = ByteData(4)..setUint32(0, _crc32(body));
  return [...len.buffer.asUint8List(), ...body, ...crc.buffer.asUint8List()];
}

/// Önceden çarpılmış RGBA'yı beyaz zemine bindirip RGB (renk türü 2) PNG
/// olarak kodlar. Satırlar "Up" süzgeciyle sıkıştırılır.
Uint8List _encodeRgbPng(Uint8List rgba, int width, int height) {
  final stride = width * 3;
  final raw = Uint8List((stride + 1) * height);
  final prev = Uint8List(stride);
  final row = Uint8List(stride);
  var o = 0;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      final a = rgba[i + 3];
      final bg = 255 - a;
      row[x * 3] = (rgba[i] + bg).clamp(0, 255);
      row[x * 3 + 1] = (rgba[i + 1] + bg).clamp(0, 255);
      row[x * 3 + 2] = (rgba[i + 2] + bg).clamp(0, 255);
    }
    raw[o++] = 2; // Up
    for (var j = 0; j < stride; j++) {
      raw[o++] = (row[j] - prev[j]) & 0xFF;
    }
    prev.setAll(0, row);
  }
  final ihdr = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8) // bit derinliği
    ..setUint8(9, 2) // renk türü: RGB
    ..setUint8(10, 0)
    ..setUint8(11, 0)
    ..setUint8(12, 0);
  return Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
    ..._chunk('IHDR', ihdr.buffer.asUint8List()),
    ..._chunk('IDAT', ZLibCodec(level: 9).encode(raw)),
    ..._chunk('IEND', const []),
  ]);
}

// ---------------------------------------------------------------------------
// Çekim
// ---------------------------------------------------------------------------

/// flutter_test gölgeleri varsayılan olarak bulanıksız, düz şekil çizer
/// (debugDisableShadows). Gerçek cihazdaki gibi yumuşak gölge için çekimde
/// açılır; test bitmeden eski değerine döner (yoksa test hata verir).
Future<void> _withShadows(Future<void> Function() body) async {
  debugDisableShadows = false;
  try {
    await body();
  } finally {
    debugDisableShadows = true;
  }
}

void _setUpDevice(WidgetTester tester) {
  tester.view.physicalSize = _logicalSize * _pixelRatio;
  tester.view.devicePixelRatio = _pixelRatio;
  const padding = FakeViewPadding(
    top: _safeTop * _pixelRatio,
    bottom: _safeBottom * _pixelRatio,
  );
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
}

/// Animasyonlar ve zaman uyumsuz yüklemeler bitsin diye birkaç kare.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Uygulamayı verilen dil ve verilerle açar.
Future<void> _pumpApp(
  WidgetTester tester,
  _Samples s, {
  required bool premium,
  required bool lightStatusBar,
  GenerateViewModel Function()? generate,
}) async {
  _setUpDevice(tester);
  final today = DateTime.now();
  final midnight = DateTime(today.year, today.month, today.day);
  // Analiz bu dosyayı test/ dışında olduğu için test saymaz; bu iki
  // yalnızca-test API'si burada bilerek kullanılır.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    'history_items_v1': HistoryItem.encodeList(s.history(midnight)),
  });
  // ignore: invalid_use_of_visible_for_testing_member
  PackageInfo.setMockInitialValues(
    appName: 'QR Pro',
    packageName: 'com.safarahmancenkci.qrpro',
    version: '1.2.1',
    buildNumber: '7',
    buildSignature: '',
  );
  MobileScannerPlatform.instance = _FakeScannerPlatform(s.wifiResult);

  await tester.pumpWidget(
    RepaintBoundary(
      key: _captureKey,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ProviderScope(
              overrides: [
                initialOnboardingDoneProvider.overrideWithValue(true),
                initialAppLanguageProvider.overrideWithValue(s.language),
                initialAppThemeModeProvider.overrideWithValue(
                  AppThemeMode.light,
                ),
                premiumProvider.overrideWith(
                  () => _FakePremium(isPremium: premium),
                ),
                if (generate != null)
                  generateViewModelProvider.overrideWith(generate),
              ],
              child: const QrProApp(),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: _IosStatusBar(light: lightStatusBar),
            ),
          ],
        ),
      ),
    ),
  );
  await _settle(tester);
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(HomeView)));

Future<void> _goToTab(WidgetTester tester, int index) async {
  _container(tester).read(navigationIndexProvider.notifier).setIndex(index);
  await _settle(tester);
}

Future<void> _capture(WidgetTester tester, String relativePath) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_captureKey),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    expect(image.width, _outWidth);
    expect(image.height, _outHeight);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    final png = _encodeRgbPng(
      data!.buffer.asUint8List(),
      _outWidth,
      _outHeight,
    );
    final file = File(relativePath);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(png);
  });
}

/// Oluşturma ekranındaki logo: uygulama ikonu. Image.file gerçek dosya
/// okuduğu için önceden (gerçek zamanda) çözülür.
Future<String> _logoFile() async {
  final src = File('assets/icon/app_icon.png');
  final dir = Directory.systemTemp.createTempSync('qrpro_shots');
  final file = File('${dir.path}/logo.png')
    ..writeAsBytesSync(src.readAsBytesSync());
  return file.path;
}

/// Dosyayı görüntü önbelleğine gerçek zamanda yükler. Ekran çizilmeden önce
/// çağrılmalı: Image.file sahte zamanda başlatırsa yükleme hiç bitmez.
Future<void> _precacheFile(String path) async {
  final done = Completer<void>();
  final stream = FileImage(File(path)).resolve(ImageConfiguration.empty);
  final listener = ImageStreamListener(
    (_, _) => done.isCompleted ? null : done.complete(),
    onError: (e, _) => done.isCompleted ? null : done.completeError(e),
  );
  stream.addListener(listener);
  await done.future;
  stream.removeListener(listener);
}

// ---------------------------------------------------------------------------
// Ekranlar
// ---------------------------------------------------------------------------

void main() {
  setUpAll(_loadFonts);

  for (final s in [_tr, _en]) {
    final lang = s.language.code!;
    final out = 'store/screenshots_ios/$lang';

    testWidgets('$lang 01 tarama', (tester) async {
      await _withShadows(() async {
        await _pumpApp(tester, s, premium: true, lightStatusBar: true);
        await _capture(tester, '$out/01_scan.png');
      });
    }, variant: _ios);

    testWidgets('$lang 02 tarama sonucu (Wi‑Fi)', (tester) async {
      await _withShadows(() async {
        await _pumpApp(tester, s, premium: true, lightStatusBar: true);
        await _container(
          tester,
        ).read(scanViewModelProvider.notifier).onDetected(s.wifiResult);
        await _settle(tester);
        await _capture(tester, '$out/02_result.png');
      });
    }, variant: _ios);

    testWidgets('$lang 03 oluştur (renk + logo)', (tester) async {
      await _withShadows(() async {
        final logo = await tester.runAsync(() async {
          final path = await _logoFile();
          await _precacheFile(path);
          return path;
        });
        await _pumpApp(
          tester,
          s,
          premium: true,
          lightStatusBar: false,
          generate: () => _FakeGenerate(
            url: s.generateUrl,
            color: const Color(0xFF4F46E5),
            logoPath: logo!,
          ),
        );
        await _goToTab(tester, 1);
        await _capture(tester, '$out/03_generate.png');
      });
    }, variant: _ios);

    testWidgets('$lang 04 geçmiş', (tester) async {
      await _withShadows(() async {
        await _pumpApp(tester, s, premium: true, lightStatusBar: false);
        await _goToTab(tester, 2);
        await _capture(tester, '$out/04_history.png');
      });
    }, variant: _ios);

    testWidgets('$lang 05 ayarlar (Premium kartı)', (tester) async {
      await _withShadows(() async {
        await _pumpApp(tester, s, premium: false, lightStatusBar: false);
        await _goToTab(tester, 3);
        await _capture(tester, '$out/05_settings.png');
      });
    }, variant: _ios);
  }

  testWidgets('IAP inceleme: Premium satın alma sayfası', (tester) async {
    await _withShadows(() async {
      await _pumpApp(
        tester,
        _en,
        premium: false,
        lightStatusBar: false,
        generate: () => _FakeGenerate(url: _en.generateUrl),
      );
      await _goToTab(tester, 1);
      final color = find.byKey(const ValueKey('generate_color'));
      await tester.ensureVisible(color);
      await _settle(tester);
      await tester.tap(color);
      await _settle(tester);
      await _capture(tester, 'store/iap_review_premium.png');
    });
  }, variant: _ios);
}

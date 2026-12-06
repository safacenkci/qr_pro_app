// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../l10n/app_localizations.dart';
import '../services/premium_service.dart';
import '../services/share_service.dart';
import '../services/gallery_service.dart';
import '../services/wifi_connect_service.dart';
import '../services/system_settings_service.dart';
import '../utils/wifi_qr.dart';
import '../viewmodels/review_prompt_viewmodel.dart';
import '../viewmodels/scan_viewmodel.dart';
import '../widgets/premium_upsell_sheet.dart';
import '../widgets/scan_result_sheet.dart';
import 'package:qr_flutter/qr_flutter.dart';

final _scannerControllerProvider =
    Provider.autoDispose<MobileScannerController>((ref) {
      final controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        formats: const [BarcodeFormat.qrCode],
      );
      ref.onDispose(controller.dispose);
      return controller;
    });

class ScanView extends ConsumerStatefulWidget {
  const ScanView({super.key});

  @override
  ConsumerState<ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends ConsumerState<ScanView> {
  final _picker = ImagePicker();
  bool _torchOn = false;
  ProviderSubscription<String?>? _pendingResultSub;
  bool _resultSheetOpen = false;
  String? _lastPresentedValue;
  String? _queuedPresentedValue;

  @override
  void initState() {
    super.initState();
    _pendingResultSub = ref.listenManual<String?>(
      scanViewModelProvider.select((s) => s.pendingResult),
      (prev, next) {
        if (next == null || next.isEmpty) return;
        unawaited(_handlePendingResult(next));
      },
    );
  }

  Future<void> _handlePendingResult(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;

    // If sheet is open and a NEW QR arrives, close the current sheet and
    // show the new one immediately after.
    if (_resultSheetOpen) {
      if (_lastPresentedValue == trimmed) return;
      _queuedPresentedValue = trimmed;
      // Close current bottom sheet (if it's still on top).
      Navigator.of(context).maybePop();
      return;
    }

    setState(() {
      _resultSheetOpen = true;
      _lastPresentedValue = trimmed;
    });

    // Clear pending result so it doesn't try to re-trigger.
    ref.read(scanViewModelProvider.notifier).consumePendingResult();

    try {
      await _showResultSheet(trimmed);
      // Sonuç gösterildi: başarılı işlem. Değerlendirme (eşik dolduysa)
      // sayfa kapandıktan sonra istenir.
      unawaited(ref.read(reviewPromptProvider).recordSuccess());
    } finally {
      if (mounted) {
        setState(() => _resultSheetOpen = false);

        // If a new QR arrived while the sheet was open, show it now.
        final queued = _queuedPresentedValue;
        _queuedPresentedValue = null;
        if (queued != null &&
            queued.isNotEmpty &&
            queued != _lastPresentedValue) {
          unawaited(_handlePendingResult(queued));
        }
      }
    }
  }

  @override
  void dispose() {
    _pendingResultSub?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(_scannerControllerProvider);
    final scanState = ref.watch(scanViewModelProvider);
    final isPremium = ref.watch(isPremiumProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: controller,
              onDetect: (capture) async {
                final barcode = capture.barcodes.firstOrNull;
                final value = barcode?.rawValue;
                if (value == null) return;

                // In normal mode, avoid repeatedly showing the same QR result
                // while it stays in the camera frame.
                if (!scanState.isBatchMode &&
                    _lastPresentedValue != null &&
                    value.trim() == _lastPresentedValue) {
                  return;
                }

                await ref
                    .read(scanViewModelProvider.notifier)
                    .onDetected(value);
              },
            ),
          ),
          // Karartılmış katman, ortada yuvarlak köşeli kesik ve köşe
          // parantezleri; kesiğin altında hizalama ipucu.
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final window = ScannerOverlayPainter.windowFor(
                  constraints.biggest,
                  compact: scanState.isBatchMode,
                );
                return Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: ScannerOverlayPainter(window: window),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 24,
                      right: 24,
                      top: window.bottom + 20,
                      child: IgnorePointer(
                        child: Text(
                          l10n.scanAlignHint,
                          key: const ValueKey('scan_align_hint'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                shadows: const [
                                  Shadow(blurRadius: 8, color: Colors.black54),
                                ],
                              ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _Pill(
                    icon: scanState.isBatchMode
                        ? Icons.playlist_add_check
                        : Icons.qr_code_scanner,
                    label: scanState.isBatchMode
                        ? l10n.scanModeBatch(scanState.batchResults.length)
                        : l10n.scanModeSingle,
                  ),
                  const Spacer(),
                  _CircleIconButton(
                    tooltip: _torchOn ? l10n.torchOn : l10n.torchOff,
                    icon: _torchOn ? Icons.flash_on : Icons.flash_off,
                    active: _torchOn,
                    onPressed: () async {
                      await controller.toggleTorch();
                      if (!mounted) return;
                      setState(() => _torchOn = !_torchOn);
                    },
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (scanState.isBatchMode) ...[
                      _BatchPanel(
                        values: scanState.batchResults,
                        onClear: () => ref
                            .read(scanViewModelProvider.notifier)
                            .clearBatch(),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('scan_gallery'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black87,
                            ),
                            onPressed: _scanFromGallery,
                            icon: const Icon(Icons.photo_library_outlined),
                            label: Text(
                              l10n.scanFromGallery,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('scan_batch_toggle'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: scanState.isBatchMode
                                  ? Colors.white.withValues(alpha: 0.28)
                                  : Colors.black.withValues(alpha: 0.35),
                              side: const BorderSide(color: Colors.white70),
                            ),
                            onPressed: () {
                              if (!isPremium) {
                                _showPremiumDialog(
                                  title: l10n.batchScanPremiumTitle,
                                  description: l10n.batchScanPremiumDescription,
                                );
                                return;
                              }
                              final sessionHadScan = ref
                                  .read(scanViewModelProvider.notifier)
                                  .toggleBatchMode();
                              // Toplu tarama oturumu bir başarı sayılır;
                              // değerlendirme kip kapandıktan sonra istenir.
                              if (sessionHadScan) {
                                unawaited(
                                  ref.read(reviewPromptProvider).recordSuccess(),
                                );
                              }
                            },
                            icon: Icon(
                              !isPremium
                                  ? Icons.lock_outline
                                  : scanState.isBatchMode
                                      ? Icons.stop_circle_outlined
                                      : Icons.playlist_add,
                            ),
                            label: Text(
                              scanState.isBatchMode
                                  ? l10n.batchScanStop
                                  : l10n.batchScanStart,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _scanFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final controller = ref.read(_scannerControllerProvider);
    try {
      final capture = await controller.analyzeImage(picked.path);
      if (!mounted) return;

      final l10n = AppLocalizations.of(context);
      if (capture == null || capture.barcodes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.scanNoQrInImage)),
        );
        return;
      }

      final value = capture.barcodes.first.rawValue;
      if (value == null || value.trim().isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.scanQrUnreadable)));
        return;
      }

      await ref.read(scanViewModelProvider.notifier).onDetected(value);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).scanImageUnsupported),
        ),
      );
    }
  }

  void _showPremiumDialog({
    required String title,
    required String description,
  }) {
    showPremiumUpsell(
      context,
      title: title,
      description: description,
    );
  }

  Future<void> _showResultSheet(String value) async {
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ScanResultSheet(
        value: value,
        onConnectWifi: _connectWifi,
        onShareWifi: (payload, shareText) =>
            _shareWifiQrAsImage(payload, shareText: shareText),
      ),
    );
  }

  /// Sonuç sayfası kapandıktan sonra çağrılır; sonuç SnackBar'la gösterilir.
  Future<void> _connectWifi(WifiQrData wifi) async {
    final l10n = AppLocalizations.of(context);
    final ok = await ref
        .read(wifiConnectServiceProvider)
        .connect(wifi, settings: ref.read(systemSettingsServiceProvider));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? l10n.wifiConnectAttempted : l10n.wifiConnectFailed),
      ),
    );
  }

  Future<bool> _shareWifiQrAsImage(
    String payload, {
    required String shareText,
  }) async {
    try {
      final painter = QrPainter(
        data: payload,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.H,
        gapless: true,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Color(0xFF111827),
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Color(0xFF111827),
        ),
      );

      final bytes = await painter.toImageData(720);
      final data = bytes?.buffer.asUint8List();
      if (data == null) return false;

      final file = await ref
          .read(galleryServiceProvider)
          .writeTempPng(data, name: 'wifi_qr.png');
      await ref.read(shareServiceProvider).shareFile(file, text: shareText);
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Kamera üstündeki karartma: ortada yuvarlak köşeli kesik ve kesiğin
/// köşelerinde beyaz parantezler.
class ScannerOverlayPainter extends CustomPainter {
  ScannerOverlayPainter({
    required this.window,
    this.radius = 24,
    this.scrim = const Color(0x99000000),
    this.bracketColor = Colors.white,
  });

  /// Kesiğin konumu ([windowFor] ile hesaplanır).
  final Rect window;
  final double radius;
  final Color scrim;
  final Color bracketColor;

  /// Kesik: kare, yatayda ortada, dikeyde biraz yukarıda. Toplu taramada
  /// alttaki liste paneline yer kalsın diye daha küçük ve daha yukarıda.
  static Rect windowFor(Size size, {bool compact = false}) {
    final side = [
      size.width * 0.72,
      size.height * (compact ? 0.34 : 0.42),
      300.0,
    ].reduce((a, b) => a < b ? a : b);
    final center = Offset(
      size.width / 2,
      size.height * (compact ? 0.34 : 0.44),
    );
    return Rect.fromCenter(center: center, width: side, height: side);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(window, Radius.circular(radius));
    final scrimPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(hole),
    );
    canvas.drawPath(scrimPath, Paint()..color = scrim);

    // Köşe parantezleri: kesiğin köşe yayını izleyen kısa L'ler.
    final paint = Paint()
      ..color = bracketColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final r = window.inflate(3);
    final rr = radius + 3;
    final len = (r.width * 0.12).clamp(16.0, 36.0);
    final arcBox = Size(rr * 2, rr * 2);

    // Sol üst
    canvas.drawPath(
      Path()
        ..moveTo(r.left, r.top + rr + len)
        ..lineTo(r.left, r.top + rr)
        ..arcTo(r.topLeft & arcBox, 3.14159265, 1.57079633, false)
        ..lineTo(r.left + rr + len, r.top),
      paint,
    );
    // Sağ üst
    canvas.drawPath(
      Path()
        ..moveTo(r.right - rr - len, r.top)
        ..lineTo(r.right - rr, r.top)
        ..arcTo(
          Offset(r.right - rr * 2, r.top) & arcBox,
          -1.57079633,
          1.57079633,
          false,
        )
        ..lineTo(r.right, r.top + rr + len),
      paint,
    );
    // Sağ alt
    canvas.drawPath(
      Path()
        ..moveTo(r.right, r.bottom - rr - len)
        ..lineTo(r.right, r.bottom - rr)
        ..arcTo(
          Offset(r.right - rr * 2, r.bottom - rr * 2) & arcBox,
          0,
          1.57079633,
          false,
        )
        ..lineTo(r.right - rr - len, r.bottom),
      paint,
    );
    // Sol alt
    canvas.drawPath(
      Path()
        ..moveTo(r.left + rr + len, r.bottom)
        ..lineTo(r.left + rr, r.bottom)
        ..arcTo(
          Offset(r.left, r.bottom - rr * 2) & arcBox,
          1.57079633,
          1.57079633,
          false,
        )
        ..lineTo(r.left, r.bottom - rr - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(ScannerOverlayPainter old) =>
      old.window != window ||
      old.radius != radius ||
      old.scrim != scrim ||
      old.bracketColor != bracketColor;
}

/// Kamera üstünde yarı saydam yuvarlak simge düğmesi.
class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  /// Açık durumda (ör. fener) beyaz zemin, koyu simge.
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? Colors.white : Colors.black.withValues(alpha: 0.4),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        color: active ? Colors.black87 : Colors.white,
        icon: Icon(icon),
      ),
    );
  }
}

/// Tarama kipi (tek / toplu) etiketi.
class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _BatchPanel extends StatelessWidget {
  const _BatchPanel({required this.values, required this.onClear});

  final List<String> values;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.batchListTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.clear),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (values.isEmpty)
              Text(l10n.batchListEmpty)
            else
              SizedBox(
                height: 120,
                child: ListView.separated(
                  itemCount: values.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      values[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

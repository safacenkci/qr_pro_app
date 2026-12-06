// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../l10n/app_localizations.dart';
import '../services/premium_service.dart';
import '../services/share_service.dart';
import '../services/url_service.dart';
import '../services/gallery_service.dart';
import '../services/wifi_connect_service.dart';
import '../services/system_settings_service.dart';
import '../utils/qr_content.dart';
import '../utils/safe_url.dart';
import '../utils/validators.dart';
import '../utils/wifi_qr.dart';
import '../viewmodels/scan_viewmodel.dart';
import '../widgets/premium_upsell_dialog.dart';
import '../widgets/qr_content_details.dart';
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
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Pill(
                    icon: Icons.qr_code_scanner,
                    label: scanState.isBatchMode
                        ? l10n.scanModeBatch(scanState.batchResults.length)
                        : l10n.scanModeSingle,
                  ),
                  _CircleIconButton(
                    tooltip: _torchOn ? l10n.torchOn : l10n.torchOff,
                    icon: _torchOn ? Icons.flash_on : Icons.flash_off,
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
                    if (scanState.isBatchMode)
                      _BatchPanel(
                        values: scanState.batchResults,
                        onClear: () => ref
                            .read(scanViewModelProvider.notifier)
                            .clearBatch(),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: _scanFromGallery,
                            icon: const Icon(Icons.photo_library_outlined),
                            label: Text(l10n.scanFromGallery),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              if (!isPremium) {
                                _showPremiumDialog(
                                  title: l10n.batchScanPremiumTitle,
                                  description: l10n.batchScanPremiumDescription,
                                );
                                return;
                              }
                              ref
                                  .read(scanViewModelProvider.notifier)
                                  .toggleBatchMode();
                            },
                            icon: Icon(
                              scanState.isBatchMode
                                  ? Icons.stop_circle_outlined
                                  : Icons.playlist_add,
                            ),
                            label: Text(
                              scanState.isBatchMode
                                  ? l10n.batchScanStop
                                  : l10n.batchScanStart,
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
    showDialog<void>(
      context: context,
      builder: (_) => PremiumUpsellDialog(
        title: title,
        description: description,
        onUpgrade: () => ref.read(premiumProvider.notifier).buy(),
      ),
    );
  }

  Future<void> _showResultSheet(String value) async {
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final wifi = WifiQr.parse(value);
        // Telefon / e-posta / SMS / kişi kartı (bkz. QrContent); bunlar URL
        // sayılmaz, SafeUrl'den zaten geçmez.
        final content = wifi == null ? QrContent.parse(value) : null;
        final isUrl = content == null && Validators.looksLikeUrl(value);
        final urlWarnings = isUrl ? SafeUrl.warningsFor(value) : null;
        final l10n = AppLocalizations.of(context);

        // For Wi‑Fi QR codes, we intentionally keep the UI minimal:
        // only "Connect" and "Share" actions (no raw payload shown).
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
            top: 8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.scanResultTitle, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (wifi != null) ...[
                Text(wifi.ssid, style: Theme.of(context).textTheme.titleMedium),
              ] else if (content != null) ...[
                Text(
                  QrContentDetails.typeLabel(l10n, content),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                  ),
                  child: SingleChildScrollView(
                    child: QrContentDetails(
                      content: content,
                      onDial: _dial,
                      onEmail: _composeEmail,
                    ),
                  ),
                ),
              ] else ...[
                // Uzun içerik (QR en çok ~7 bin karakter) sayfayı taşırmasın.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.4,
                  ),
                  child: SingleChildScrollView(child: SelectableText(value)),
                ),
                if (urlWarnings != null && urlWarnings.hasUserInfo) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.linkRealHost(urlWarnings.host),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                if (urlWarnings != null && urlWarnings.insecure) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.linkInsecureWarning,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                  ),
                ],
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (wifi != null)
                    FilledButton.icon(
                      onPressed: () async {
                        // Close sheet before starting connect flow.
                        Navigator.of(context).pop();
                        final ok = await ref
                            .read(wifiConnectServiceProvider)
                            .connect(
                              wifi,
                              settings: ref.read(systemSettingsServiceProvider),
                            );
                        if (!mounted) return;
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? l10n.wifiConnectAttempted
                                  : l10n.wifiConnectFailed,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.wifi),
                      label: Text(l10n.wifiConnect),
                    ),
                  if (wifi != null)
                    FilledButton.tonalIcon(
                      onPressed: () async {
                        // Share as a QR image, not as plain text.
                        final ok = await _shareWifiQrAsImage(
                          value,
                          shareText: l10n.wifiQrShareText,
                        );
                        if (!mounted) return;
                        if (!ok) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(l10n.wifiShareFailed)),
                          );
                        }
                      },
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.share),
                    ),
                  // İletişim içeriği: uygun sistem uygulamasını açan düğme.
                  // Alanlar tek tek kopyalanır (QrContentDetails).
                  if (content is QrPhone)
                    FilledButton.icon(
                      onPressed: () => _dial(content),
                      icon: const Icon(Icons.call_outlined),
                      label: Text(l10n.actionCall),
                    ),
                  if (content is QrSms)
                    FilledButton.icon(
                      onPressed: () => _composeSms(content),
                      icon: const Icon(Icons.sms_outlined),
                      label: Text(l10n.actionSms),
                    ),
                  if (content is QrEmail)
                    FilledButton.icon(
                      onPressed: () => _composeEmail(content),
                      icon: const Icon(Icons.email_outlined),
                      label: Text(l10n.actionEmail),
                    ),
                  if (content is QrContact && content.phones.isNotEmpty)
                    FilledButton.icon(
                      onPressed: () => _dial(QrPhone(content.phones.first)),
                      icon: const Icon(Icons.call_outlined),
                      label: Text(l10n.actionCall),
                    ),
                  if (content is QrContact && content.emails.isNotEmpty)
                    FilledButton.tonalIcon(
                      onPressed: () => _composeEmail(
                        QrEmail(address: content.emails.first),
                      ),
                      icon: const Icon(Icons.email_outlined),
                      label: Text(l10n.actionEmail),
                    ),
                  if (wifi == null && content == null)
                    FilledButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: value));
                        if (!mounted || !context.mounted) return;
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(content: Text(l10n.copied)),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: Text(l10n.copy),
                    ),
                  if (wifi == null)
                    FilledButton.tonalIcon(
                      onPressed: () async {
                        await ref.read(shareServiceProvider).shareText(value);
                      },
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.share),
                    ),
                  if (wifi == null && isUrl)
                    FilledButton.tonalIcon(
                      onPressed: () async {
                        final ok = await ref
                            .read(urlServiceProvider)
                            .openExternal(value);
                        if (!mounted || !context.mounted) return;
                        if (!ok) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(l10n.linkOpenFailed)),
                          );
                        }
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: Text(l10n.open),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  // Telefon / e-posta / SMS: yalnızca kullanıcı düğmeye basınca sistem
  // uygulaması açılır; arama ya da gönderme orada kullanıcıya kalır.
  Future<void> _dial(QrPhone phone) =>
      _openSystemApp(() => ref.read(urlServiceProvider).dial(phone));

  Future<void> _composeEmail(QrEmail email) =>
      _openSystemApp(() => ref.read(urlServiceProvider).composeEmail(email));

  Future<void> _composeSms(QrSms sms) =>
      _openSystemApp(() => ref.read(urlServiceProvider).composeSms(sms));

  Future<void> _openSystemApp(Future<bool> Function() open) async {
    final ok = await open();
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).actionNoApp)),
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

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.88),
        shape: const CircleBorder(),
        child: IconButton(onPressed: onPressed, icon: Icon(icon)),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 18), const SizedBox(width: 8), Text(label)],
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

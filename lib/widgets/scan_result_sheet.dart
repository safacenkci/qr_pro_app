import 'dart:async';

// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../services/share_service.dart';
import '../services/url_service.dart';
import '../utils/app_theme.dart';
import '../utils/qr_content.dart';
import '../utils/safe_url.dart';
import '../utils/validators.dart';
import '../utils/wifi_qr.dart';
import 'qr_content_details.dart';
import 'qr_kind.dart';

/// Tarama sonucu alt sayfası: üstte tür simgesi ve adı, sağda kapat; içerik
/// ayrı bir kartta; altta tam genişlik birincil eylem (Aç / Bağlan / Ara /
/// E-posta yaz / SMS gönder), ikincil Kopyala ve Paylaş, en altta
/// "Yeniden tara".
///
/// Sayfa açıkken alttaki SnackBar sayfanın arkasında kalır; bu yüzden
/// uygulama açılamadı / bağlantı açılamadı / paylaşılamadı hataları sayfanın
/// içinde gösterilir, kopyalama da düğmenin üzerinde onaylanır.
class ScanResultSheet extends ConsumerStatefulWidget {
  const ScanResultSheet({
    super.key,
    required this.value,
    required this.onConnectWifi,
    required this.onShareWifi,
  });

  /// Taranan ham değer (kırpılmış).
  final String value;

  /// Wi‑Fi'ye bağlanma. Sayfa önce kapanır, sonra çağrılır (sonuç SnackBar'la
  /// tarama ekranında gösterilir).
  final ValueChanged<WifiQrData> onConnectWifi;

  /// Wi‑Fi QR'ını görsel olarak paylaşır; başarısızsa false.
  final Future<bool> Function(String payload, String shareText) onShareWifi;

  @override
  ConsumerState<ScanResultSheet> createState() => _ScanResultSheetState();
}

class _ScanResultSheetState extends ConsumerState<ScanResultSheet> {
  String? _error;
  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  void _setError(String? message) {
    if (!mounted) return;
    setState(() => _error = message);
  }

  /// Telefon / e-posta / SMS: yalnızca kullanıcı düğmeye basınca sistem
  /// uygulaması açılır; arama ya da gönderme orada kullanıcıya kalır.
  Future<void> _openSystemApp(Future<bool> Function(UrlService) open) async {
    _setError(null);
    final ok = await open(ref.read(urlServiceProvider));
    if (ok || !mounted) return;
    _setError(AppLocalizations.of(context).actionNoApp);
  }

  Future<void> _dial(QrPhone phone) => _openSystemApp((s) => s.dial(phone));

  Future<void> _composeEmail(QrEmail email) =>
      _openSystemApp((s) => s.composeEmail(email));

  Future<void> _composeSms(QrSms sms) =>
      _openSystemApp((s) => s.composeSms(sms));

  Future<void> _openLink() async {
    _setError(null);
    final ok = await ref.read(urlServiceProvider).openExternal(widget.value);
    if (ok || !mounted) return;
    _setError(AppLocalizations.of(context).linkOpenFailed);
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.value));
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _share() async {
    _setError(null);
    try {
      await ref.read(shareServiceProvider).shareText(widget.value);
    } catch (_) {
      if (!mounted) return;
      _setError(AppLocalizations.of(context).shareFailed);
    }
  }

  Future<void> _shareWifi() async {
    _setError(null);
    final l10n = AppLocalizations.of(context);
    // Wi‑Fi düz metin değil, QR görseli olarak paylaşılır.
    final ok = await widget.onShareWifi(widget.value, l10n.wifiQrShareText);
    if (ok || !mounted) return;
    _setError(l10n.wifiShareFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final value = widget.value;

    final wifi = WifiQr.parse(value);
    // Telefon / e-posta / SMS / kişi kartı (bkz. QrContent); bunlar URL
    // sayılmaz, SafeUrl'den zaten geçmez.
    final content = wifi == null ? QrContent.parse(value) : null;
    final isUrl = wifi == null && content == null && Validators.looksLikeUrl(value);
    final kind = wifi != null
        ? QrKind.wifi
        : content != null
            ? QrKind.fromContent(content)
            : isUrl
                ? QrKind.link
                : QrKind.text;

    final copyButton = _copied
        ? (Icons.check, l10n.copied)
        : (Icons.copy, l10n.copy);

    // (simge, metin, eylem): birincil tam genişlik, ikinciller yan yana.
    final (IconData, String, VoidCallback)? primary;
    final secondary = <(IconData, String, VoidCallback)>[];
    switch (kind) {
      case QrKind.wifi:
        primary = (
          Icons.wifi,
          l10n.wifiConnect,
          () {
            // Bağlanma akışından önce sayfa kapanır.
            Navigator.of(context).pop();
            widget.onConnectWifi(wifi!);
          },
        );
        secondary.add((Icons.share_outlined, l10n.share, _shareWifi));
      case QrKind.link:
        primary = (Icons.open_in_new, l10n.open, _openLink);
        secondary
          ..add((copyButton.$1, copyButton.$2, _copy))
          ..add((Icons.share_outlined, l10n.share, _share));
      case QrKind.phone:
        primary = (
          Icons.call_outlined,
          l10n.actionCall,
          () => _dial(content! as QrPhone),
        );
        secondary.add((Icons.share_outlined, l10n.share, _share));
      case QrKind.email:
        primary = (
          Icons.email_outlined,
          l10n.actionEmail,
          () => _composeEmail(content! as QrEmail),
        );
        secondary.add((Icons.share_outlined, l10n.share, _share));
      case QrKind.sms:
        primary = (
          Icons.sms_outlined,
          l10n.actionSms,
          () => _composeSms(content! as QrSms),
        );
        secondary.add((Icons.share_outlined, l10n.share, _share));
      case QrKind.contact:
        final contact = content! as QrContact;
        final call = contact.phones.isEmpty
            ? null
            : (
                Icons.call_outlined,
                l10n.actionCall,
                () => _dial(QrPhone(contact.phones.first)),
              );
        final email = contact.emails.isEmpty
            ? null
            : (
                Icons.email_outlined,
                l10n.actionEmail,
                () => _composeEmail(QrEmail(address: contact.emails.first)),
              );
        primary = call ?? email;
        if (call != null && email != null) secondary.add(email);
        secondary.add((Icons.share_outlined, l10n.share, _share));
      case QrKind.text:
        primary = (copyButton.$1, copyButton.$2, _copy);
        secondary.add((Icons.share_outlined, l10n.share, _share));
    }

    final maxContentHeight = MediaQuery.of(context).size.height * 0.4;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 12,
          top: 16,
          bottom: 8 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                QrKindAvatar(kind: kind),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    kind.label(l10n),
                    key: const ValueKey('scan_result_type'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.close,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ContentCard(
                    maxHeight: maxContentHeight,
                    child: switch (kind) {
                      QrKind.wifi => _WifiDetails(wifi: wifi!),
                      QrKind.link || QrKind.text => _PlainValue(
                          value: value,
                          isUrl: isUrl,
                        ),
                      _ => QrContentDetails(
                          content: content!,
                          onDial: _dial,
                          onEmail: _composeEmail,
                        ),
                    },
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.topCenter,
                    child: _error == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: _InlineError(message: _error!),
                          ),
                  ),
                  const SizedBox(height: 20),
                  if (primary != null) ...[
                    FilledButton.icon(
                      key: const ValueKey('scan_result_primary'),
                      onPressed: primary.$3,
                      icon: Icon(primary.$1),
                      label: Text(primary.$2),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      for (final (i, action) in secondary.indexed) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: action.$3,
                            icon: Icon(action.$1),
                            label: Text(
                              action.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton.icon(
                      key: const ValueKey('scan_result_again'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(l10n.scanAgain),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// İçeriğin durduğu yumuşak yüzeyli kart; uzun içerik (QR en çok ~7 bin
/// karakter) sayfayı taşırmasın diye kendi içinde kayar.
class _ContentCard extends StatelessWidget {
  const _ContentCard({required this.maxHeight, required this.child});

  final double maxHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(
                alpha: 0.5,
              ),
        ),
      ),
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: child,
      ),
    );
  }
}

/// Bağlantı ya da düz metin; bağlantıda güvenlik uyarıları.
class _PlainValue extends StatelessWidget {
  const _PlainValue({required this.value, required this.isUrl});

  final String value;
  final bool isUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final warnings = isUrl ? SafeUrl.warningsFor(value) : null;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(value, style: theme.textTheme.bodyLarge),
          if (warnings != null && warnings.hasUserInfo) ...[
            const SizedBox(height: 10),
            Text(
              l10n.linkRealHost(warnings.host),
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (warnings != null && warnings.insecure) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lock_open,
                  size: 16,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.linkInsecureWarning,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Wi‑Fi: yalnızca ağ adı ve güvenlik türü; parola gösterilmez.
class _WifiDetails extends StatelessWidget {
  const _WifiDetails({required this.wifi});

  final WifiQrData wifi;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final auth = wifi.auth.trim();
    final security = auth.isEmpty || auth.toLowerCase() == 'nopass'
        ? l10n.wifiAuthNone
        : auth.toUpperCase();
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.wifiSsidLabel, style: labelStyle),
          Text(
            wifi.ssid,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(l10n.wifiSecurityLabel, style: labelStyle),
          Text(security, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('scan_result_error'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(AppTheme.fieldRadius),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: cs.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: cs.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

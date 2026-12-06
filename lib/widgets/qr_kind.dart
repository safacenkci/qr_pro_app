// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../utils/qr_content.dart';
import '../utils/validators.dart';
import '../utils/wifi_qr.dart';

/// QR içeriğinin görünümde kullanılan türü: başlık, simge ve renk seçimi için.
/// Sıra tarama sonucu sayfasıyla aynı: önce Wi‑Fi, sonra iletişim içerikleri
/// ([QrContent]), sonra bağlantı; hiçbiri değilse düz metin.
enum QrKind {
  link,
  wifi,
  phone,
  email,
  sms,
  contact,
  text;

  static QrKind of(String value) {
    if (WifiQr.parse(value) != null) return QrKind.wifi;
    final content = QrContent.parse(value);
    if (content != null) return fromContent(content);
    if (Validators.looksLikeUrl(value)) return QrKind.link;
    return QrKind.text;
  }

  static QrKind fromContent(QrContent content) {
    return switch (content) {
      QrPhone() => QrKind.phone,
      QrEmail() => QrKind.email,
      QrSms() => QrKind.sms,
      QrContact() => QrKind.contact,
    };
  }

  IconData get icon {
    return switch (this) {
      QrKind.link => Icons.link,
      QrKind.wifi => Icons.wifi,
      QrKind.phone => Icons.call_outlined,
      QrKind.email => Icons.email_outlined,
      QrKind.sms => Icons.sms_outlined,
      QrKind.contact => Icons.contact_page_outlined,
      QrKind.text => Icons.notes,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      QrKind.link => l10n.contentTypeLink,
      QrKind.wifi => l10n.generateTypeWifi,
      QrKind.phone => l10n.generateTypePhone,
      QrKind.email => l10n.generateTypeEmail,
      QrKind.sms => l10n.generateTypeSms,
      QrKind.contact => l10n.generateTypeContact,
      QrKind.text => l10n.generateTypeText,
    };
  }
}

/// Türün simgesini taşıyan yuvarlak rozet (tarama sonucu başlığı, geçmiş
/// satırları).
class QrKindAvatar extends StatelessWidget {
  const QrKindAvatar({
    super.key,
    required this.kind,
    this.size = 44,
    this.background,
    this.foreground,
  });

  final QrKind kind;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? cs.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        kind.icon,
        size: size * 0.5,
        color: foreground ?? cs.onPrimaryContainer,
      ),
    );
  }
}

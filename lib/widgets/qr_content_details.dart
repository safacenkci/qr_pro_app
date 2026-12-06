import 'dart:async';

// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../utils/qr_content.dart';

/// Taranan telefon / e-posta / SMS / kişi kartı içeriğini okunur satırlarla
/// gösterir. Her satırda kopyala düğmesi; kişi kartındaki telefon ve e-posta
/// satırlarında ayrıca Ara / E-posta yaz düğmesi vardır. Uygulama açma işi
/// çağırana bırakılır ([onDial], [onEmail]); burada yalnızca düğmeler var.
class QrContentDetails extends StatelessWidget {
  const QrContentDetails({
    super.key,
    required this.content,
    required this.onDial,
    required this.onEmail,
  });

  final QrContent content;
  final ValueChanged<QrPhone> onDial;
  final ValueChanged<QrEmail> onEmail;

  /// İçerik türünün başlığı (ör. "Telefon", "Kişi kartı").
  static String typeLabel(AppLocalizations l10n, QrContent content) {
    return switch (content) {
      QrPhone() => l10n.generateTypePhone,
      QrEmail() => l10n.generateTypeEmail,
      QrSms() => l10n.generateTypeSms,
      QrContact() => l10n.generateTypeContact,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = content;
    final rows = <Widget>[
      ...switch (c) {
        QrPhone() => [_FieldRow(label: l10n.fieldPhone, value: c.number)],
        QrEmail() => [
            _FieldRow(label: l10n.fieldEmail, value: c.address),
            if (c.subject.isNotEmpty)
              _FieldRow(label: l10n.fieldSubject, value: c.subject),
            if (c.body.isNotEmpty)
              _FieldRow(label: l10n.fieldMessage, value: c.body),
          ],
        QrSms() => [
            _FieldRow(label: l10n.fieldPhone, value: c.number),
            if (c.message.isNotEmpty)
              _FieldRow(label: l10n.fieldMessage, value: c.message),
          ],
        QrContact() => [
            if (c.name.isNotEmpty)
              _FieldRow(label: l10n.fieldName, value: c.name),
            if (c.organization.isNotEmpty)
              _FieldRow(label: l10n.fieldOrganization, value: c.organization),
            for (final phone in c.phones)
              _FieldRow(
                label: l10n.fieldPhone,
                value: phone,
                actionIcon: Icons.call_outlined,
                actionTooltip: l10n.actionCall,
                onAction: () => onDial(QrPhone(phone)),
              ),
            for (final email in c.emails)
              _FieldRow(
                label: l10n.fieldEmail,
                value: email,
                actionIcon: Icons.email_outlined,
                actionTooltip: l10n.actionEmail,
                onAction: () => onEmail(QrEmail(address: email)),
              ),
          ],
      },
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }
}

class _FieldRow extends StatefulWidget {
  const _FieldRow({
    required this.label,
    required this.value,
    this.actionIcon,
    this.actionTooltip,
    this.onAction,
  });

  final String label;
  final String value;
  final IconData? actionIcon;
  final String? actionTooltip;
  final VoidCallback? onAction;

  @override
  State<_FieldRow> createState() => _FieldRowState();
}

class _FieldRowState extends State<_FieldRow> {
  // Sayfa açıkken alttaki SnackBar görünmeyebilir; kopyalandığını düğmedeki
  // onay simgesi gösterir.
  bool _copied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.value));
    if (!mounted) return;
    setState(() => _copied = true);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SelectableText(widget.value, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
          if (widget.onAction != null)
            IconButton(
              tooltip: widget.actionTooltip,
              onPressed: widget.onAction,
              icon: Icon(widget.actionIcon),
            ),
          IconButton(
            tooltip: _copied ? l10n.copied : l10n.copy,
            onPressed: _copy,
            icon: Icon(_copied ? Icons.check : Icons.copy),
          ),
        ],
      ),
    );
  }
}

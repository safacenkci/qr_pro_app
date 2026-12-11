// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../utils/store_platform.dart';
import '../widgets/section_header.dart';
import 'onboarding_view.dart';

/// Ayarlar → Yardım: açılır kapanır sık sorulan sorular ve tanıtımı yeniden
/// gösterme düğmesi. Cevaplar uygulamanın gerçek davranışını anlatır; bir
/// akış değişirse ilgili metin de güncellenmeli.
class HelpView extends StatelessWidget {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final faqs = <(IconData, String, String)>[
      (Icons.qr_code_scanner, l10n.helpScanQuestion, l10n.helpScanAnswer),
      (
        Icons.photo_library_outlined,
        l10n.helpGalleryQuestion,
        l10n.helpGalleryAnswer,
      ),
      (Icons.playlist_add_check, l10n.helpBatchQuestion, l10n.helpBatchAnswer),
      (Icons.wifi, l10n.helpWifiQuestion, l10n.helpWifiAnswerText),
      (Icons.qr_code_2, l10n.helpCreateQuestion, l10n.helpCreateAnswer),
      (
        Icons.share_outlined,
        l10n.helpSaveShareQuestion,
        l10n.helpSaveShareAnswer,
      ),
      (Icons.history, l10n.helpHistoryQuestion, l10n.helpHistoryAnswer),
      (
        Icons.workspace_premium_outlined,
        l10n.helpRestoreQuestion,
        l10n.helpRestoreAnswerText,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionHeader(l10n.helpFaqTitle),
          Card(
            child: Column(
              children: [
                for (final (i, (icon, question, answer)) in faqs.indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: 56),
                  _FaqTile(
                    key: ValueKey('help_faq_$i'),
                    icon: icon,
                    question: question,
                    answer: answer,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            key: const ValueKey('help_show_walkthrough'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (routeContext) => OnboardingView(
                  onFinished: () => Navigator.of(routeContext).pop(),
                ),
              ),
            ),
            icon: const Icon(Icons.auto_stories_outlined),
            label: Text(l10n.helpShowWalkthrough),
          ),
        ],
      ),
    );
  }
}

/// Soru başlıklı, dokununca cevabı açılan satır.
class _FaqTile extends StatelessWidget {
  const _FaqTile({
    super.key,
    required this.icon,
    required this.question,
    required this.answer,
  });

  final IconData icon;
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ExpansionTile(
      // Kartın içinde: açılınca çizgi çizilmesin.
      shape: const Border(),
      collapsedShape: const Border(),
      leading: Icon(icon, color: cs.primary),
      title: Text(
        question,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      expandedAlignment: AlignmentDirectional.centerStart,
      childrenPadding: const EdgeInsetsDirectional.fromSTEB(56, 0, 16, 16),
      children: [
        Text(
          answer,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

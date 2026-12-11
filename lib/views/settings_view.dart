// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_config.dart';
import '../l10n/app_localizations.dart';
import '../services/feedback_service.dart';
import '../services/premium_service.dart';
import '../services/review_service.dart';
import '../services/url_service.dart';
import '../utils/store_platform.dart';
import '../viewmodels/locale_viewmodel.dart';
import '../viewmodels/theme_viewmodel.dart';
import '../widgets/premium_upsell_sheet.dart';
import '../widgets/section_header.dart';
import '../widgets/theme_picker_sheet.dart';
import 'help_view.dart';

final _packageInfoProvider = FutureProvider<PackageInfo>((ref) {
  return PackageInfo.fromPlatform();
});

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(localeViewModelProvider);
    final themeMode = ref.watch(themeViewModelProvider);
    final premium = ref.watch(premiumProvider);
    final notifier = ref.read(premiumProvider.notifier);
    final isPremium = premium.isPremium;
    final price = premium.product?.price;
    final version = ref.watch(_packageInfoProvider).whenOrNull(
          data: (info) => '${info.version} (${info.buildNumber})',
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _PlanCard(
            isPremium: isPremium,
            busy: premium.busy,
            price: price,
            onBuy: notifier.buy,
            onRestore: notifier.restore,
          ),
          SectionHeader(l10n.settingsSectionAppearance),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('settings_theme'),
                  leading: const _TileIcon(Icons.dark_mode_outlined),
                  title: Text(l10n.themeTitle),
                  subtitle: Text(themeModeLabel(l10n, themeMode)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showThemePickerSheet(context),
                ),
                const Divider(height: 1, indent: 72),
                ListTile(
                  key: const ValueKey('settings_language'),
                  leading: const _TileIcon(Icons.language),
                  title: Text(l10n.language),
                  subtitle: Text(_languageLabel(l10n, language)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _pickLanguage(context, ref, language),
                ),
              ],
            ),
          ),
          SectionHeader(l10n.settingsSectionSupport),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('settings_help'),
                  leading: const _TileIcon(Icons.help_outline),
                  title: Text(l10n.helpTitle),
                  subtitle: Text(l10n.helpSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const HelpView()),
                  ),
                ),
                // iOS'ta App Store kimliği girilene kadar satır gizlenir.
                if (AppConfig.storeUrl != null) ...[
                  const Divider(height: 1, indent: 72),
                  ListTile(
                    key: const ValueKey('settings_rate'),
                    leading: const _TileIcon(Icons.star_outline),
                    title: Text(l10n.rateApp),
                    subtitle: Text(l10n.rateAppSubtitleText),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _rateApp(context, ref),
                  ),
                ],
                const Divider(height: 1, indent: 72),
                ListTile(
                  key: const ValueKey('settings_feedback'),
                  leading: const _TileIcon(Icons.mail_outline),
                  title: Text(l10n.sendFeedback),
                  subtitle: Text(l10n.sendFeedbackSubtitle),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => _sendFeedback(context, ref),
                ),
              ],
            ),
          ),
          SectionHeader(l10n.settingsSectionAbout),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('settings_privacy'),
                  leading: const _TileIcon(Icons.privacy_tip_outlined),
                  title: Text(l10n.privacyPolicy),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => ref
                      .read(urlServiceProvider)
                      .openExternal(AppConfig.privacyPolicyUrl),
                ),
                const Divider(height: 1, indent: 72),
                ListTile(
                  key: const ValueKey('settings_version'),
                  leading: const _TileIcon(Icons.info_outline),
                  title: Text(l10n.version),
                  subtitle: Text(version ?? '…'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Mağazadaki uygulama sayfasını açar; mağaza uygulaması açılamazsa web
  /// sayfası.
  Future<void> _rateApp(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (await ref.read(reviewServiceProvider).openStoreListing()) return;
    final url = AppConfig.storeUrl;
    final opened =
        url != null && await ref.read(urlServiceProvider).openExternal(url);
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.storeOpenFailedText)));
    }
  }

  /// Sürüm bilgisiyle doldurulmuş geri bildirim e-postası açar. E-posta
  /// uygulaması yoksa adres, kopyalama düğmesiyle birlikte gösterilir.
  Future<void> _sendFeedback(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final feedback = ref.read(feedbackServiceProvider);
    PackageInfo? info;
    try {
      info = await ref.read(_packageInfoProvider.future);
    } catch (_) {
      info = null;
    }
    final uri = FeedbackService.mailUri(
      l10n: l10n,
      version: info?.version ?? '?',
      buildNumber: info?.buildNumber,
      androidVersion: await feedback.androidVersion(),
    );
    if (await ref.read(urlServiceProvider).openMailto(uri)) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.feedbackNoMailApp(AppConfig.supportEmail)),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: l10n.copy,
          onPressed: () => Clipboard.setData(
            const ClipboardData(text: AppConfig.supportEmail),
          ),
        ),
      ),
    );
  }

  /// Dil adları kendi dillerinde yazılır (Türkçe / English); böylece yanlış
  /// dile geçen kullanıcı da kendi dilini bulur.
  static String _languageLabel(AppLocalizations l10n, AppLanguage language) {
    return switch (language) {
      AppLanguage.system => l10n.languageSystem,
      AppLanguage.tr => 'Türkçe',
      AppLanguage.en => 'English',
    };
  }

  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    AppLanguage current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showDialog<AppLanguage>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.language),
        children: [
          RadioGroup<AppLanguage>(
            groupValue: current,
            onChanged: (v) => Navigator.of(context).pop(v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final language in AppLanguage.values)
                  RadioListTile<AppLanguage>(
                    value: language,
                    title: Text(_languageLabel(l10n, language)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (selected == null || selected == current) return;
    await ref.read(localeViewModelProvider.notifier).setLanguage(selected);
  }
}

/// Ayarlar satırlarının başındaki yuvarlak simge. Bölümler (Görünüm, Destek,
/// Hakkında) [SectionHeader] başlıklı kartlardır.
class _TileIcon extends StatelessWidget {
  const _TileIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: cs.onSecondaryContainer),
    );
  }
}

/// Plan kartı. Premium'da kısa bir teşekkür; ücretsiz planda Premium alt
/// sayfasıyla aynı dil: tikli fayda listesi, fiyat (mağazadan geldiyse),
/// "tek seferlik" notu, tam genişlik satın al ve altında geri yükle.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.isPremium,
    required this.busy,
    required this.price,
    required this.onBuy,
    required this.onRestore,
  });

  final bool isPremium;
  final bool busy;
  final String? price;
  final VoidCallback onBuy;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final header = Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isPremium ? cs.primary : cs.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isPremium ? Icons.workspace_premium : Icons.lock_outline,
            color: isPremium ? cs.onPrimary : cs.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isPremium ? l10n.premiumActive : l10n.freePlan,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isPremium
                    ? l10n.premiumActiveDescription
                    : l10n.freePlanDescription,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Card(
      color: isPremium ? cs.primaryContainer.withValues(alpha: 0.5) : null,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            if (!isPremium) ...[
              const SizedBox(height: 18),
              const Divider(height: 1),
              const SizedBox(height: 14),
              Text(
                l10n.premiumTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const PremiumBenefitList(),
              const SizedBox(height: 16),
              PremiumPriceLine(price: price),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: busy ? null : onBuy,
                icon: busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.workspace_premium),
                label: Text(l10n.getPremium),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: busy ? null : onRestore,
                child: Text(l10n.restorePurchase),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

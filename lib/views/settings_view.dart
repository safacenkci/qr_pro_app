// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_config.dart';
import '../l10n/app_localizations.dart';
import '../services/premium_service.dart';
import '../services/url_service.dart';
import '../viewmodels/locale_viewmodel.dart';
import '../widgets/premium_upsell_sheet.dart';

final _packageInfoProvider = FutureProvider<PackageInfo>((ref) {
  return PackageInfo.fromPlatform();
});

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(localeViewModelProvider);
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
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const _TileIcon(Icons.language),
                  title: Text(l10n.language),
                  subtitle: Text(_languageLabel(l10n, language)),
                  onTap: () => _pickLanguage(context, ref, language),
                ),
                const Divider(height: 1, indent: 72),
                ListTile(
                  leading: const _TileIcon(Icons.privacy_tip_outlined),
                  title: Text(l10n.privacyPolicy),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => ref
                      .read(urlServiceProvider)
                      .openExternal(AppConfig.privacyPolicyUrl),
                ),
                const Divider(height: 1, indent: 72),
                ListTile(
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

/// Ayarlar satırlarının başındaki yuvarlak simge.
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

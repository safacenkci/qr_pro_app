// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../services/premium_service.dart';

/// Premium özelliğe dokunulunca alttan açılan tanıtım sayfası. Satın alma ve
/// geri yükleme sonucu [HomeView]'daki SnackBar ile gösterilir; bu yüzden
/// sayfa işlem başlamadan kapanır (SnackBar sayfanın arkasında kalmasın).
Future<void> showPremiumUpsell(
  BuildContext context, {
  required String title,
  required String description,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => PremiumUpsellSheet(title: title, description: description),
  );
}

class PremiumUpsellSheet extends ConsumerWidget {
  const PremiumUpsellSheet({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final premium = ref.watch(premiumProvider);
    // Fiyat yalnızca mağazadan ürün bilgisi geldiyse gösterilir.
    final price = premium.product?.price;

    void closeThen(Future<void> Function(PremiumService) action) {
      final notifier = ref.read(premiumProvider.notifier);
      Navigator.of(context).pop();
      action(notifier);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
              tooltip: l10n.close,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ),
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.workspace_premium,
                size: 38,
                color: cs.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          const PremiumBenefitList(),
          const SizedBox(height: 20),
          PremiumPriceLine(price: price),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('premium_buy'),
            onPressed: premium.busy ? null : () => closeThen((n) => n.buy()),
            icon: const Icon(Icons.workspace_premium),
            label: Text(l10n.getPremium),
          ),
          const SizedBox(height: 4),
          TextButton(
            key: const ValueKey('premium_restore'),
            onPressed:
                premium.busy ? null : () => closeThen((n) => n.restore()),
            child: Text(l10n.restorePurchase),
          ),
        ],
      ),
    );
  }
}

/// Premium'un açtığı özellikler: tikli liste (alt sayfa ve Ayarlar kartı).
class PremiumBenefitList extends StatelessWidget {
  const PremiumBenefitList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final benefits = <(IconData, String)>[
      (Icons.palette_outlined, l10n.premiumBenefitColor),
      (Icons.image_outlined, l10n.premiumBenefitLogo),
      (Icons.playlist_add, l10n.premiumBenefitBatch),
      (Icons.table_chart_outlined, l10n.premiumBenefitCsv),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (icon, text) in benefits)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 22,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
                const SizedBox(width: 8),
                Icon(
                  icon,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Mağaza fiyatı (varsa) ve "tek seferlik ödeme" notu. Fiyat bilinmiyorsa
/// yalnızca not gösterilir; fiyat uydurulmaz.
class PremiumPriceLine extends StatelessWidget {
  const PremiumPriceLine({super.key, required this.price});

  final String? price;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        if (price != null)
          Text(
            price!,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        Text(
          l10n.premiumOneTimePayment,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

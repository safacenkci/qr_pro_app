// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/history_item.dart';
import '../services/premium_service.dart';
import '../services/share_service.dart';
import '../services/url_service.dart';
import '../utils/app_theme.dart';
import '../utils/qr_content.dart';
import '../utils/validators.dart';
import '../utils/wifi_qr.dart';
import '../viewmodels/history_viewmodel.dart';
import '../widgets/premium_upsell_sheet.dart';
import '../widgets/qr_kind.dart';

enum _HistoryAppAction { clearAll }

enum _HistoryItemAction { copy, share, open, delete }

class HistoryView extends ConsumerStatefulWidget {
  const HistoryView({super.key});

  @override
  ConsumerState<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends ConsumerState<HistoryView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(historyQueryProvider).text,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyViewModelProvider);
    final filtered = ref.watch(filteredHistoryProvider);
    final query = ref.watch(historyQueryProvider);
    final isPremium = ref.watch(isPremiumProvider);
    final l10n = AppLocalizations.of(context);
    // Yerel ayara uygun kısa tarih ve saat (tr: 24.11.2026 14:05,
    // en: 11/24/2026 2:05 PM).
    final df = DateFormat.yMd(l10n.localeName).add_jm();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        actions: [
          IconButton(
            tooltip: isPremium ? l10n.exportCsv : l10n.exportCsvPremium,
            icon: Icon(isPremium ? Icons.download : Icons.lock_outline),
            onPressed: () async {
              if (!isPremium) {
                _showPremiumDialog(context);
                return;
              }
              try {
                final file = await ref
                    .read(historyViewModelProvider.notifier)
                    .exportCsv();
                await ref
                    .read(shareServiceProvider)
                    .shareFile(file, text: l10n.csvShareText);
              } catch (_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
              }
            },
          ),
          PopupMenuButton<void>(
            // NOTE: PopupMenuButton intentionally does NOT call onSelected
            // when the returned value is null. So we must use a non-null value.
            itemBuilder: (context) => [
              PopupMenuItem<_HistoryAppAction>(
                value: _HistoryAppAction.clearAll,
                child: Text(l10n.deleteAll),
              ),
            ],
            onSelected: (_) async {
              await ref.read(historyViewModelProvider.notifier).clearAll();
              if (!context.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.historyCleared)));
            },
          ),
        ],
      ),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.errorWithDetail('$e'))),
        data: (all) {
          if (all.isEmpty) {
            return _EmptyState(
              key: const ValueKey('history_empty'),
              icon: Icons.history,
              title: l10n.historyEmpty,
              message: l10n.historyEmptyHint,
            );
          }
          final items = filtered.asData?.value ?? all;

          return Column(
            children: [
              _SearchBar(controller: _searchController, query: query),
              Expanded(
                child: items.isEmpty
                    ? _EmptyState(
                        icon: Icons.search_off,
                        title: l10n.historyNoMatches,
                      )
                    : _buildList(context, items, df),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<HistoryItem> items,
    DateFormat df,
  ) {
    final l10n = AppLocalizations.of(context);
    // Bugün / Dün: yalnızca saat; bu yıl: gün ay saat; daha eski: tam tarih.
    final timeFormat = DateFormat.jm(l10n.localeName);
    final sameYear = DateFormat.MMMd(l10n.localeName).add_jm();
    final now = DateTime.now();
    final groups = _groupByDay(items, now);

    // Başlıklar ve satırlar tek düz listede: (başlık, null, _) ya da
    // (null, kayıt, grup). Bugün / Dün'de yalnızca saat, eskilerde tarih.
    final entries = <(String?, HistoryItem?, _DayGroup)>[
      for (final (group, groupItems) in groups) ...[
        (switch (group) {
          _DayGroup.today => l10n.historyToday,
          _DayGroup.yesterday => l10n.historyYesterday,
          _DayGroup.older => l10n.historyOlder,
        }, null, group),
        for (final item in groupItems) (null, item, group),
      ],
    ];

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final (header, item, group) = entries[i];
        if (header != null) return _GroupHeader(header);
        final format = switch (group) {
          _DayGroup.older when item!.createdAt.year == now.year => sameYear,
          _DayGroup.older => df,
          _ => timeFormat,
        };
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildRow(context, item!, format.format(item.createdAt)),
        );
      },
    );
  }

  Widget _buildRow(BuildContext context, HistoryItem item, String when) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final isUrl = Validators.looksLikeUrl(item.value);
    final wifi = WifiQr.parse(item.value);
    final titleText = wifi?.ssid ?? _contentTitle(item.value);
    final radius = BorderRadius.circular(AppTheme.cardRadius);

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(color: cs.errorContainer, borderRadius: radius),
        child: Icon(Icons.delete_outline, color: cs.onErrorContainer),
      ),
      onDismissed: (_) async {
        await ref.read(historyViewModelProvider.notifier).deleteById(item.id);
      },
      child: Card(
        child: ListTile(
          minTileHeight: 68,
          contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 4),
          leading: _HistoryAvatar(item: item),
          title: Text(
            titleText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(l10n.historyItemSubtitle(item.type.name, when)),
          trailing: PopupMenuButton<_HistoryItemAction>(
            onSelected: (action) async {
              switch (action) {
                case _HistoryItemAction.copy:
                  await Clipboard.setData(ClipboardData(text: item.value));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.copied)));
                  break;
                case _HistoryItemAction.share:
                  await ref.read(shareServiceProvider).shareText(item.value);
                  break;
                case _HistoryItemAction.open:
                  if (isUrl) {
                    await ref.read(urlServiceProvider).openExternal(item.value);
                  }
                  break;
                case _HistoryItemAction.delete:
                  await ref
                      .read(historyViewModelProvider.notifier)
                      .deleteById(item.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.deleted)));
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _HistoryItemAction.copy,
                child: Text(l10n.copy),
              ),
              PopupMenuItem(
                value: _HistoryItemAction.share,
                child: Text(l10n.share),
              ),
              if (isUrl)
                PopupMenuItem(
                  value: _HistoryItemAction.open,
                  child: Text(l10n.openLink),
                ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: _HistoryItemAction.delete,
                child: Text(l10n.delete),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  /// Kayıtları Bugün / Dün / Daha eski diye ayırır (yerel saate göre). Grup
  /// içindeki sıra korunur; boş gruplar atlanır.
  static List<(_DayGroup, List<HistoryItem>)> _groupByDay(
    List<HistoryItem> items,
    DateTime now,
  ) {
    final yesterday = now.subtract(const Duration(days: 1));
    final buckets = {for (final g in _DayGroup.values) g: <HistoryItem>[]};
    for (final item in items) {
      final group = _isSameDay(item.createdAt, now)
          ? _DayGroup.today
          : _isSameDay(item.createdAt, yesterday)
              ? _DayGroup.yesterday
              : _DayGroup.older;
      buckets[group]!.add(item);
    }
    return [
      for (final g in _DayGroup.values)
        if (buckets[g]!.isNotEmpty) (g, buckets[g]!),
    ];
  }

  /// Tanınan iletişim içeriğinde okunur başlık (ad, numara, adres); diğer
  /// içeriklerde ham değer.
  static String _contentTitle(String value) {
    final content = QrContent.parse(value);
    return switch (content) {
      QrPhone(:final number) => number,
      QrSms(:final number) => number,
      QrEmail(:final address) => address,
      QrContact() => [
        content.name,
        content.organization,
        ...content.phones,
        ...content.emails,
      ].firstWhere((e) => e.isNotEmpty, orElse: () => value),
      null => value,
    };
  }

  void _showPremiumDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showPremiumUpsell(
      context,
      title: l10n.csvPremiumTitle,
      description: l10n.csvPremiumDescription,
    );
  }
}

/// Arama kutusu (hap biçimli, yüzey dolgulu) ve Tümü / Taranan /
/// Oluşturulan hap süzgeçleri.
class _SearchBar extends ConsumerWidget {
  const _SearchBar({required this.controller, required this.query});

  final TextEditingController controller;
  final HistoryQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final vm = ref.read(historyQueryProvider.notifier);
    const pill = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(999)),
      borderSide: BorderSide.none,
    );
    final filters = <(HistoryFilter, String)>[
      (HistoryFilter.all, l10n.historyFilterAll),
      (HistoryFilter.scanned, l10n.historyFilterScanned),
      (HistoryFilter.generated, l10n.historyFilterGenerated),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('history_search'),
            controller: controller,
            onChanged: vm.setText,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.historySearchHint,
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: cs.surfaceContainerHigh,
              border: pill,
              enabledBorder: pill,
              focusedBorder: pill.copyWith(
                borderSide: BorderSide(color: cs.primary, width: 1.6),
              ),
              suffixIcon: query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.historySearchClear,
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        controller.clear();
                        vm.setText('');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (filter, label) in filters)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      key: ValueKey('history_filter_${filter.name}'),
                      label: Text(label),
                      selected: query.filter == filter,
                      showCheckmark: false,
                      onSelected: (_) => vm.setFilter(filter),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _DayGroup { today, yesterday, older }

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// İçerik türü simgesi (yuvarlak) ve köşesinde taranan / oluşturulan rozeti.
/// Taranan kayıtlar birincil, oluşturulanlar üçüncül renk tonunda.
class _HistoryAvatar extends StatelessWidget {
  const _HistoryAvatar({required this.item});

  final HistoryItem item;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scanned = item.type == HistoryItemType.scanned;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          QrKindAvatar(
            kind: QrKind.of(item.value),
            size: 46,
            background: scanned ? cs.primaryContainer : cs.tertiaryContainer,
            foreground:
                scanned ? cs.onPrimaryContainer : cs.onTertiaryContainer,
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: cs.surface,
                shape: BoxShape.circle,
                border: Border.all(color: cs.surfaceContainerLow, width: 2),
              ),
              child: Icon(
                scanned ? Icons.qr_code_scanner : Icons.qr_code_2,
                size: 13,
                color: scanned ? cs.primary : cs.tertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Boş durum: büyük yuvarlak simge, başlık ve isteğe bağlı kısa açıklama.
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
  });

  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: cs.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

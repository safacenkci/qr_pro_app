import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/history_item.dart';
import '../services/export_service.dart';
import '../services/history_storage_service.dart';
import '../utils/qr_content.dart';

class HistoryViewModel extends AsyncNotifier<List<HistoryItem>> {
  /// Geçmişte tutulan en çok kayıt. Toplu taramada aynı kod her ~1,2 sn'de
  /// yeniden eklenebildiğinden sınırsız büyüme SharedPreferences'ı şişirir
  /// (her kayıtta tüm liste yeniden yazılır). Sınır aşılınca en eskiler düşer.
  static const maxItems = 1000;

  @override
  Future<List<HistoryItem>> build() async {
    final storage = ref.read(historyStorageProvider);
    return storage.load();
  }

  Future<void> addScanned(String value) async {
    await _addItem(
      HistoryItem(
        id: const Uuid().v4(),
        type: HistoryItemType.scanned,
        value: value,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> addGenerated(String value) async {
    await _addItem(
      HistoryItem(
        id: const Uuid().v4(),
        type: HistoryItemType.generated,
        value: value,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> _addItem(HistoryItem item) async {
    final storage = ref.read(historyStorageProvider);
    final current = state.asData?.value ?? await storage.load();
    final updated = [item, ...current.take(maxItems - 1)];
    state = AsyncData(updated);
    await storage.save(updated);
  }

  Future<void> deleteById(String id) async {
    final storage = ref.read(historyStorageProvider);
    final current = state.asData?.value ?? await storage.load();
    final updated = current.where((e) => e.id != id).toList(growable: false);
    state = AsyncData(updated);
    await storage.save(updated);
  }

  Future<void> clearAll() async {
    final storage = ref.read(historyStorageProvider);
    state = const AsyncData([]);
    await storage.clear();
  }

  Future<File> exportCsv() async {
    final items = state.asData?.value ?? const [];
    final exporter = ref.read(exportServiceProvider);
    return exporter.exportHistoryToCsv(items);
  }
}

final historyViewModelProvider =
    AsyncNotifierProvider<HistoryViewModel, List<HistoryItem>>(
      HistoryViewModel.new,
    );

/// Geçmiş listesinde gösterilen kayıt türü.
enum HistoryFilter { all, scanned, generated }

/// Geçmiş ekranındaki arama metni ve tür süzgeci. CSV dışa aktarma bundan
/// bağımsızdır; her zaman tüm geçmişi verir.
class HistoryQuery {
  const HistoryQuery({this.text = '', this.filter = HistoryFilter.all});

  final String text;
  final HistoryFilter filter;

  HistoryQuery copyWith({String? text, HistoryFilter? filter}) =>
      HistoryQuery(text: text ?? this.text, filter: filter ?? this.filter);

  /// Büyük/küçük harf duyarsız karşılaştırma için metni indirger. Türkçe
  /// İ/I/ı/i dördü de "i" sayılır: "istanbul" araması "İSTANBUL" ve
  /// "ISTANBUL"u bulur. ("İ".toLowerCase() birleşik noktalı "i" verir; "I"
  /// ise "ı" değil "i" olur.)
  static String fold(String value) {
    return value
        .replaceAll('İ', 'i')
        .replaceAll('I', 'i')
        .replaceAll('ı', 'i')
        .toLowerCase()
        .replaceAll('\u0307', '');
  }

  /// [items] içinden süzgece ve arama metnine uyanlar (sıra korunur). Arama
  /// ham değerde ve tanınan içeriğin okunur alanlarında (ör. mailto: konusu
  /// yüzde kodlu olsa da çözülmüş hâli) yapılır.
  List<HistoryItem> apply(List<HistoryItem> items) {
    final needle = fold(text.trim());
    return items
        .where((item) {
          switch (filter) {
            case HistoryFilter.all:
              break;
            case HistoryFilter.scanned:
              if (item.type != HistoryItemType.scanned) return false;
            case HistoryFilter.generated:
              if (item.type != HistoryItemType.generated) return false;
          }
          if (needle.isEmpty) return true;
          if (fold(item.value).contains(needle)) return true;
          final content = QrContent.parse(item.value);
          if (content == null) return false;
          return content.fields.any((f) => fold(f).contains(needle));
        })
        .toList(growable: false);
  }
}

class HistoryQueryViewModel extends Notifier<HistoryQuery> {
  @override
  HistoryQuery build() => const HistoryQuery();

  void setText(String text) => state = state.copyWith(text: text);

  void setFilter(HistoryFilter filter) =>
      state = state.copyWith(filter: filter);
}

final historyQueryProvider =
    NotifierProvider<HistoryQueryViewModel, HistoryQuery>(
      HistoryQueryViewModel.new,
    );

/// Arama ve süzgeç uygulanmış geçmiş.
final filteredHistoryProvider = Provider<AsyncValue<List<HistoryItem>>>((ref) {
  final history = ref.watch(historyViewModelProvider);
  final query = ref.watch(historyQueryProvider);
  return history.whenData(query.apply);
});

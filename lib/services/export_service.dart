import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../models/history_item.dart';

class ExportService {
  static const _filePrefix = 'qr_history_';

  /// Geçmişi CSV olarak geçici klasöre yazar (paylaşım için).
  ///
  /// Dosya kalıcı belgeler klasörüne değil önbelleğe yazılır: geçmiş Wi‑Fi
  /// parolaları içerebilir; önbellek yedeklenmez ve sistemce temizlenebilir.
  /// Önceki dışa aktarımlar (eski sürümlerin belgeler klasörüne bıraktıkları
  /// dahil) silinir.
  Future<File> exportHistoryToCsv(List<HistoryItem> items) async {
    final csv = buildCsv(items);
    final dir = await getTemporaryDirectory();
    await _deleteOldExports(dir);
    try {
      await _deleteOldExports(await getApplicationDocumentsDirectory());
    } catch (_) {
      // Eski dosyaların temizliği en iyi çabayla yapılır.
    }
    final file = File(
      '${dir.path}/$_filePrefix${DateTime.now().millisecondsSinceEpoch}.csv',
    );
    await file.writeAsString(csv, flush: true);
    return file;
  }

  /// CSV metnini üretir. QR içeriği güvenilmez olduğundan hücreler tablo
  /// programlarında formül olarak çalışmayacak biçimde kaçırılır.
  static String buildCsv(List<HistoryItem> items) {
    final rows = <List<String>>[
      ['id', 'type', 'value', 'createdAt'],
      ...items.map(
        (e) => [
          e.id,
          e.type.name,
          escapeCsvFormula(e.value),
          e.createdAt.toIso8601String(),
        ],
      ),
    ];
    return const ListToCsvConverter().convert(rows);
  }

  /// CSV/formül enjeksiyonuna karşı: `=`, `+`, `-`, `@`, sekme ya da satır
  /// başı ile başlayan hücrenin başına `'` eklenir (OWASP önerisi). Excel,
  /// LibreOffice ve Google Sheets bu hücreyi metin olarak gösterir.
  static String escapeCsvFormula(String value) {
    if (value.isEmpty) return value;
    const triggers = {'=', '+', '-', '@', '\t', '\r'};
    if (triggers.contains(value[0])) return "'$value";
    return value;
  }

  Future<void> _deleteOldExports(Directory dir) async {
    try {
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (name.startsWith(_filePrefix) && name.endsWith('.csv')) {
          await entity.delete();
        }
      }
    } catch (_) {
      // Klasör yoksa ya da dosya silinemiyorsa dışa aktarımı engelleme.
    }
  }
}

final exportServiceProvider = Provider<ExportService>((ref) {
  return ExportService();
});

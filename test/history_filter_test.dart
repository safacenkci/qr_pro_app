import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qr_pro_app/models/history_item.dart';
import 'package:qr_pro_app/viewmodels/history_viewmodel.dart';

HistoryItem _item(String id, HistoryItemType type, String value) => HistoryItem(
  id: id,
  type: type,
  value: value,
  createdAt: DateTime.utc(2026, 1, 1),
);

void main() {
  final items = [
    _item('1', HistoryItemType.scanned, 'https://example.com/İSTANBUL'),
    _item('2', HistoryItemType.generated, 'Merhaba Dünya'),
    _item('3', HistoryItemType.scanned, 'ISPARTA ılık'),
    _item(
      '4',
      HistoryItemType.generated,
      'mailto:ali@example.com?subject=Toplant%C4%B1%20%C3%B6zeti',
    ),
    _item(
      '5',
      HistoryItemType.scanned,
      'BEGIN:VCARD\r\nVERSION:3.0\r\nFN:Ayşe Yılmaz\r\nEND:VCARD',
    ),
  ];

  List<String> ids(HistoryQuery q) => q.apply(items).map((e) => e.id).toList();

  group('HistoryQuery', () {
    test('süzgeç: tümü / taranan / oluşturulan, sıra korunur', () {
      expect(ids(const HistoryQuery()), ['1', '2', '3', '4', '5']);
      expect(ids(const HistoryQuery(filter: HistoryFilter.scanned)), [
        '1',
        '3',
        '5',
      ]);
      expect(ids(const HistoryQuery(filter: HistoryFilter.generated)), [
        '2',
        '4',
      ]);
    });

    test('büyük/küçük harf duyarsız, Türkçe İ/I/ı/i', () {
      expect(ids(const HistoryQuery(text: 'istanbul')), ['1']);
      expect(ids(const HistoryQuery(text: 'İstanbul')), ['1']);
      expect(ids(const HistoryQuery(text: 'ISTANBUL')), ['1']);
      expect(ids(const HistoryQuery(text: 'isparta')), ['3']);
      expect(ids(const HistoryQuery(text: 'ILIK')), ['3']);
      expect(ids(const HistoryQuery(text: 'dünya')), ['2']);
      expect(ids(const HistoryQuery(text: 'DÜNYA')), ['2']);
      expect(ids(const HistoryQuery(text: '  merhaba ')), ['2']);
    });

    test('tanınan içerikte okunur alanlarda da arar', () {
      // Konu QR'da yüzde kodlu; çözülmüş hâliyle bulunur.
      expect(ids(const HistoryQuery(text: 'toplantı özeti')), ['4']);
      expect(ids(const HistoryQuery(text: 'ayşe yılmaz')), ['5']);
    });

    test('arama ve süzgeç birlikte; eşleşme yoksa boş', () {
      expect(
        ids(
          const HistoryQuery(text: 'example', filter: HistoryFilter.generated),
        ),
        ['4'],
      );
      expect(ids(const HistoryQuery(text: 'yok-boyle-bir-sey')), isEmpty);
    });

    test('fold', () {
      expect(HistoryQuery.fold('İIıi'), 'iiii');
      expect(HistoryQuery.fold('ÇĞÖŞÜ'), 'çğöşü');
    });
  });

  test(
    'filteredHistoryProvider süzer; geçmiş ve CSV kaynağı tümünü tutar',
    () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final vm = container.read(historyViewModelProvider.notifier);
      await container.read(historyViewModelProvider.future);
      await vm.addScanned('taranan bir');
      await vm.addGenerated('oluşturulan iki');

      container
          .read(historyQueryProvider.notifier)
          .setFilter(HistoryFilter.generated);
      final filtered = container.read(filteredHistoryProvider).asData!.value;
      expect(filtered.map((e) => e.value), ['oluşturulan iki']);

      container.read(historyQueryProvider.notifier).setText('TARANAN');
      expect(container.read(filteredHistoryProvider).asData!.value, isEmpty);

      // Geçmişin kendisi (CSV dışa aktarmanın kaynağı) süzülmez.
      expect(container.read(historyViewModelProvider).asData!.value.length, 2);
    },
  );
}

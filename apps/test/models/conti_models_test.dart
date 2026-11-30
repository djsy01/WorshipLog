import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/contis/models/conti.dart';
import 'package:worship_log/features/contis/models/conti_detail.dart';
import 'package:worship_log/features/history/models/history_record.dart';

import '../support/fixtures.dart';

void main() {
  test('Conti counts songs and parses the worship and creation dates', () {
    final conti = Conti.fromJson(contiJson);

    expect(conti.title, '주일 예배');
    expect(conti.createdBy, 'leader');
    expect(conti.songCount, 1);
    expect(conti.worshipDate, DateTime(2026, 4, 19));
    expect(conti.createdAt, DateTime.utc(2026, 4, 15, 12));
  });

  test('ContiDetail parses song overrides, sheet files and room shares', () {
    final conti = ContiDetail.fromJson(contiJson);
    final item = conti.songs.single;

    expect(conti.sharedRoomIds, {'room-1'});
    expect(item.songId, item.song.id);
    expect(item.song.title, '목자의 노래');
    expect(item.song.defaultKey, 'G');
    expect(item.key, 'A');
    expect(item.sheets.single.id, 'sheet-1');
    expect(item.sheets.single.url, '/sheet.pdf');
  });

  test(
    'HistoryRecord parses a linked conti and localizes its creation date',
    () {
      final record = HistoryRecord.fromJson(historyJson);

      expect(record.id, 'record-1');
      expect(record.contiId, 'conti-1');
      expect(record.conti?.title, '주일 예배');
      expect(record.worshipDate, DateTime(2026, 4, 19));
      expect(record.createdAt, DateTime.parse(timestamp).toLocal());
    },
  );

  test('HistoryRecord tolerates missing conti and invalid dates', () {
    final record = HistoryRecord.fromJson({
      'id': 'record-2',
      'worshipDate': 'invalid',
    });

    expect(record.conti, isNull);
    expect(record.contiId, isNull);
    expect(record.worshipDate, isNull);
    expect(record.createdAt, isNull);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/songs/widgets/song_detail_sheet.dart';

import 'session.dart';
import 'ui.dart';

void songFlows() {
  testWidgets('song creation looks up and saves a real Bible verse', (
    tester,
  ) async {
    await start(tester);
    await tab(tester, '찬양');
    await tap(tester, find.byTooltip('새 찬양 등록'));
    await input(tester, '곡명 *', 'E2E 성경 검색 찬양');
    await input(tester, '아티스트 / 찬양팀 *', 'E2E');
    await input(tester, '말씀 구절', '시 23:1');
    final result = find.widgetWithText(ListTile, '시 23:1');
    await tester.pump(const Duration(milliseconds: 350));
    await settle(tester);
    expect(result, findsOneWidget);
    await tester.ensureVisible(result);
    await screenshot(tester, '06-bible-search');
    await tap(tester, result);
    expect(tester.widget<TextField>(field('말씀 구절')).controller?.text, '시 23:1');
    await textTap(tester, '등록');
    await tap(tester, find.text('E2E 성경 검색 찬양'));
    expect(
      find.descendant(
        of: find.byType(SongDetailSheet),
        matching: find.text('📖 시 23:1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('today verse card filters the list through the API', (
    tester,
  ) async {
    await start(tester);
    await tab(tester, '찬양');
    expect(find.text('E2E 일반 찬양'), findsOneWidget);
    await textTap(tester, '이 말씀으로 찬양 찾기');
    await settle(tester);
    expect(find.text('E2E 오늘의 찬양'), findsOneWidget);
    expect(find.text('E2E 일반 찬양'), findsNothing);
    await screenshot(tester, '07-verse-filter');
  });
}

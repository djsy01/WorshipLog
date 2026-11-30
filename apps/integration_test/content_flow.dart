import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'session.dart';
import 'ui.dart';

void contentFlows() {
  testWidgets('community lists, writes, comments and deletes own content', (
    tester,
  ) async {
    await start(tester);
    await textTap(tester, '커뮤니티');
    expect(find.text('E2E 기존 글'), findsOneWidget);
    await textTap(tester, '글쓰기');
    await input(tester, '제목', 'E2E 새 글');
    await input(tester, '내용', 'E2E 새 글 본문');
    await textTap(tester, '등록');
    await textTap(tester, 'E2E 새 글');
    expect(find.text('E2E 새 글 본문'), findsOneWidget);
    await input(tester, '댓글을 입력하세요', 'E2E 새 댓글');
    await textTap(tester, '등록');
    expect(find.text('E2E 새 댓글'), findsOneWidget);
    await screenshot(tester, '04-community');
    await tap(tester, find.byTooltip('댓글 삭제'));
    await textTap(tester, '삭제');
    expect(find.text('E2E 새 댓글'), findsNothing);
    await tap(tester, find.byTooltip('게시글 삭제'));
    await textTap(tester, '삭제');
    expect(find.text('E2E 새 글'), findsNothing);
    expect(find.text('E2E 기존 글'), findsOneWidget);
  });

  testWidgets('today meditation opens and persists an edited note', (
    tester,
  ) async {
    await start(tester);
    await textTap(tester, '말씀 묵상');
    expect(find.text('E2E 기존 묵상'), findsOneWidget);
    await textTap(tester, '오늘 묵상');
    expect(find.text('묵상 메모'), findsOneWidget);
    await input(tester, '묵상', 'E2E 수정한 묵상');
    await textTap(tester, '저장');
    expect(find.text('E2E 수정한 묵상'), findsOneWidget);
    await screenshot(tester, '05-meditation');
    await back(tester);
    await textTap(tester, '말씀 묵상');
    await textTap(tester, '메모');
    expect(
      tester.widget<TextField>(field('묵상')).controller?.text,
      'E2E 수정한 묵상',
    );
  });
}

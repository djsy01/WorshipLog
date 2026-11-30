import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/core/token_storage.dart';

import 'session.dart';
import 'ui.dart';

void settingsFlows() {
  testWidgets('login, account information and settings logout', (tester) async {
    await TokenStorage.clear();
    await start(tester);
    await tab(tester, '설정');
    expect(find.text('E2E A'), findsOneWidget);
    expect(find.text('${email('A')}\n일반 사용자'), findsOneWidget);
    await screenshot(tester, '01-settings');
    await tap(tester, find.widgetWithText(ListTile, '로그아웃'));
    expect(find.text('로그아웃할까요?'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilledButton, '로그아웃'));
    expect(find.widgetWithText(FilledButton, '로그인'), findsOneWidget);
    expect(await TokenStorage.getAccessToken(), isNull);
  });

  testWidgets('history opens the linked conti and deletes the record', (
    tester,
  ) async {
    await start(tester);
    await tab(tester, '설정');
    await textTap(tester, '예배 히스토리');
    expect(find.text('E2E 오늘의 찬양 D'), findsOneWidget);
    await screenshot(tester, '02-history');
    await textTap(tester, conti);
    expect(find.text('콘티 편집'), findsOneWidget);
    expect(find.text('E2E 오늘의 찬양'), findsOneWidget);
    await back(tester);
    await tap(tester, find.byTooltip('예배 기록 삭제'));
    await tap(tester, find.widgetWithText(TextButton, '삭제'));
    expect(find.text('아직 예배 기록이 없습니다.'), findsOneWidget);
  });

  testWidgets('settings opens the guide', (tester) async {
    await start(tester);
    await tab(tester, '설정');
    await textTap(tester, '사용 가이드');
    expect(find.widgetWithText(AppBar, '사용 가이드'), findsOneWidget);
    expect(find.text('찬양 추가하기'), findsOneWidget);
    await screenshot(tester, '03-guide');
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'session.dart';
import 'ui.dart';

void sharingFlow() {
  testWidgets('leader shares a conti to the room and unshares it', (
    tester,
  ) async {
    await start(tester);
    await tab(tester, '콘티');
    await textTap(tester, conti);
    await textTap(tester, '팀 채팅방에 공유');
    await textTap(tester, team);
    await textTap(tester, '# $room');
    expect(find.text('공유 중'), findsOneWidget);
    await tap(tester, find.byTooltip('닫기'));
    await tab(tester, '팀');
    await textTap(tester, room);
    await tap(tester, find.widgetWithText(Tab, '콘티'));
    expect(find.text(conti), findsOneWidget);
    await screenshot(tester, '11-room-share');
    await tap(tester, find.byTooltip('공유 해제'));
    expect(find.text('공유된 콘티가 없습니다.'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'session.dart';
import 'team_ui.dart';
import 'ui.dart';

void renameFlow(String role) {
  testWidgets('$role can rename both the team and the room', (tester) async {
    await openTeam(tester, role);
    final roomMenu = find.byTooltip('채팅방 설정');
    await rename(tester, orgMenu(), '팀', '$team $role 변경');
    await rename(tester, roomMenu, '채팅방', '$room $role 변경');
    await screenshot(tester, '10-rename-${role.toLowerCase()}');
    await rename(tester, orgMenu(), '팀', team);
    await rename(tester, roomMenu, '채팅방', room);
  });
}

void memberVisibilityFlow() {
  testWidgets('member has no team or room rename or member actions', (
    tester,
  ) async {
    await openTeam(tester, 'C');
    expect(find.byTooltip('채팅방 설정'), findsNothing);
    await tap(tester, orgMenu());
    expect(find.text('이름 변경'), findsNothing);
    expect(find.text('팀 초대'), findsNothing);
    await tester.tapAt(const Offset(15, 200));
    await settle(tester);
    await openMembers(tester);
    expect(find.byTooltip('멤버 관리'), findsNothing);
    expect(find.widgetWithText(ListTile, 'E2E C (나)'), findsOneWidget);
  });
}

void subLeaderKickFlow() {
  testWidgets('sub-leader can only manage members and can kick one', (
    tester,
  ) async {
    await openTeam(tester, 'B');
    await openMembers(tester);
    expect(memberMenu('A'), findsNothing);
    expect(memberMenu('B (나)'), findsNothing);
    await expectActions(tester, 'C', ['추방']);
    await tap(tester, memberMenu('C'));
    await tester.tap(find.text('추방'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('멤버 추방'), findsOneWidget);
    await screenshot(tester, '12-kick-confirmation');
    await tap(tester, find.widgetWithText(TextButton, '추방'));
    expect(find.text('E2E C'), findsNothing);
    expect(find.text('$team 멤버 (2명)'), findsOneWidget);
  });
}

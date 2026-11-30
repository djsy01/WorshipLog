import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/teams/widgets/org_widgets.dart';

import 'session.dart';
import 'ui.dart';

Future<void> openTeam(WidgetTester tester, String role) async {
  await start(tester, role);
  await tab(tester, '팀');
  expect(find.text(team), findsOneWidget);
  expect(find.text(room), findsOneWidget);
}

Finder orgMenu() => find
    .descendant(
      of: find.byType(OrgSection),
      matching: find.byType(PopupMenuButton<String>),
    )
    .first;

Future<void> openMembers(WidgetTester tester) =>
    tap(tester, find.byTooltip('멤버 관리'));

Finder memberMenu(String role) => find.descendant(
  of: find.widgetWithText(ListTile, 'E2E $role'),
  matching: find.byTooltip('멤버 관리'),
);

Future<void> expectActions(
  WidgetTester tester,
  String role,
  List<String> labels,
) async {
  await tap(tester, memberMenu(role));
  const allActions = ['부방장 지정', '부방장 해제', '방장 이전', '추방'];
  for (final action in allActions) {
    expect(
      find.text(action),
      labels.contains(action) ? findsOneWidget : findsNothing,
    );
  }
  await tester.tapAt(const Offset(15, 200));
  await settle(tester);
}

Future<void> rename(
  WidgetTester tester,
  Finder menu,
  String label,
  String name,
) async {
  await tap(tester, menu);
  await textTap(tester, '이름 변경');
  await input(tester, '$label 이름', name);
  await textTap(tester, '저장');
  expect(find.text(name), findsOneWidget);
}

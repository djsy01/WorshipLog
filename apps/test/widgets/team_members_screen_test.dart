import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/teams/screens/team_members_screen.dart';

import '../support/fake_api.dart';
import '../support/team_fixture.dart';
import '../support/widget_harness.dart';

void main() {
  const labels = ['부방장 지정', '부방장 해제', '방장 이전', '추방'];
  const menus = {
    'leader': {
      'sub_leader': ['부방장 해제', '방장 이전', '추방'],
      'member': ['부방장 지정', '방장 이전', '추방'],
    },
    'sub_leader': {
      'member': ['추방'],
    },
    'member': <String, List<String>>{},
  };

  for (final (role, allowed) in menus.entries.map((e) => (e.key, e.value))) {
    testWidgets('$role sees only the actions allowed for each target', (
      tester,
    ) async {
      mockSession(role);
      FakeApi.install({
        'GET organizations': (_) => jsonResponse([teamJson]),
        'GET organizations/invites': (_) => jsonResponse([]),
      });

      await pumpScreen(tester, const TeamMembersScreen(orgId: 'team-1'));
      await tester.pumpAndSettle();
      expect(find.text('예배팀 멤버 (3명)'), findsOneWidget);

      for (final target in teamRoles.entries) {
        final isMe = target.key == role;
        final tile = find.widgetWithText(
          ListTile,
          isMe ? '${target.value} (나)' : target.value,
        );
        expect(tile, findsOneWidget);
        final menu = find.descendant(
          of: tile,
          matching: find.byTooltip('멤버 관리'),
        );
        final expected = allowed[target.key];
        if (expected == null) {
          expect(menu, findsNothing);
          continue;
        }
        expect(menu, findsOneWidget);
        await tester.tap(menu);
        await tester.pumpAndSettle();
        for (final label in labels) {
          expect(
            find.text(label),
            expected.contains(label) ? findsOneWidget : findsNothing,
          );
        }
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
      }
    });
  }
}

import 'package:flutter_test/flutter_test.dart';

import 'session.dart';
import 'team_permissions.dart';
import 'team_sharing.dart';
import 'team_ui.dart';
import 'ui.dart';

void teamFlows() {
  testWidgets('leader sees allowed actions and toggles sub-leader twice', (
    tester,
  ) async {
    await openTeam(tester, 'A');
    await openMembers(tester);
    await expectActions(tester, 'B', ['부방장 해제', '방장 이전', '추방']);
    await expectActions(tester, 'C', ['부방장 지정', '방장 이전', '추방']);
    expect(memberMenu('A (나)'), findsNothing);
    await screenshot(tester, '08-team-members');
    await tap(tester, memberMenu('B'));
    await textTap(tester, '부방장 해제');
    expect(find.text('멤버 · ${email('B')}'), findsOneWidget);
    await tap(tester, memberMenu('B'));
    await textTap(tester, '부방장 지정');
    expect(find.text('부방장 · ${email('B')}'), findsOneWidget);
  });

  testWidgets('leader can submit an email invite', (tester) async {
    await openTeam(tester, 'A');
    await tap(tester, orgMenu());
    await textTap(tester, '팀 초대');
    await input(tester, '초대할 이메일 주소', email('D'));
    await textTap(tester, '이메일 초대');
    final success = find.text('${email('D')}님께 초대장을 보냈습니다.');
    final unavailable = find.textContaining(RegExp('메일.*(설정|구성).*(않|없)'));
    expect(success.evaluate().length + unavailable.evaluate().length, 1);
    await screenshot(tester, '09-invite');
  });

  sharingFlow();
  renameFlow('A');
  memberVisibilityFlow();
  renameFlow('B');
  subLeaderKickFlow();
}

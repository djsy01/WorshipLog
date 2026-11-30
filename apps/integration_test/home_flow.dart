import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/contis/screens/contis_screen.dart';

import 'session.dart';
import 'ui.dart';

void homeFlows() {
  testWidgets('home recent contis switches to the conti tab', (tester) async {
    await start(tester);
    await tester.ensureVisible(find.text('전체 보기'));
    await screenshot(tester, '13-home-recent-contis');
    await textTap(tester, '전체 보기');
    expect(find.byType(ContisScreen), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
    expect(find.text(conti), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:worship_log/core/token_storage.dart';
import 'package:worship_log/features/settings/screens/settings_screen.dart';

import '../support/fake_api.dart';
import '../support/widget_harness.dart';

void main() {
  setUp(() {
    mockSession('member');
    PackageInfo.setMockInitialValues(
      appName: 'WorshipLog',
      packageName: 'test.worshiplog',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('displays account name, email and role', (tester) async {
    FakeApi.install({});
    await pumpScreen(tester, const SettingsScreen());
    await tester.pumpAndSettle();

    expect(find.text('테스트 사용자'), findsOneWidget);
    expect(find.text('member@example.com\n일반 사용자'), findsOneWidget);
  });

  testWidgets('logout clears the session only after confirmation', (
    tester,
  ) async {
    final api = FakeApi.install({'POST auth/logout': (_) => jsonResponse({})});
    await pumpScreen(tester, const SettingsScreen());
    await tester.pumpAndSettle();
    final logout = find.widgetWithText(ListTile, '로그아웃');

    await tester.tap(logout);
    await tester.pumpAndSettle();
    expect(find.text('로그아웃할까요?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(api.requests, isEmpty);
    expect(await TokenStorage.getAccessToken(), 'test-access');

    await tester.tap(logout);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '로그아웃'));
    await tester.pumpAndSettle();
    expect(api.requests.single.path, 'auth/logout');
    expect(await TokenStorage.getAccessToken(), isNull);
    expect(find.text('계정 정보 없음'), findsOneWidget);
  });
}

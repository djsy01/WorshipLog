import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/auth/screens/login_screen.dart';
import 'package:worship_log/features/auth/screens/register_screen.dart';

import '../support/fake_api.dart';
import '../support/widget_harness.dart';

void main() {
  setUp(mockSession);

  const cases = [
    (LoginScreen(), '로그인', '이메일과 비밀번호를 입력해 주세요.'),
    (RegisterScreen(), '가입하기', '이름, 이메일, 비밀번호를 입력해 주세요.'),
  ];

  for (final (screen, button, message) in cases) {
    testWidgets('$button explains missing fields without submitting', (
      tester,
    ) async {
      final api = FakeApi.install({});
      await pumpScreen(tester, screen);
      await tester.pumpAndSettle();

      final submit = find.widgetWithText(FilledButton, button);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(find.text(message), findsOneWidget);
      expect(api.requests, isEmpty);
    });
  }
}

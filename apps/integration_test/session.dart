import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/core/token_storage.dart';
import 'package:worship_log/features/auth/providers/auth_provider.dart';
import 'package:worship_log/main.dart';

import 'ui.dart';

const team = 'E2E 예배팀';
const room = 'E2E 채팅방';
const conti = 'E2E 예배 콘티';
String email(String role) =>
    'worshiplog-e2e-${role.toLowerCase()}@example.test';

Future<void> start(WidgetTester tester, [String role = 'A']) async {
  if ((await TokenStorage.getUser())?.email != email(role)) {
    await TokenStorage.clear();
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authProvider.overrideWith(
          (_) => AuthNotifier(getNotificationToken: () async => null),
        ),
      ],
      child: const WorshipLogApp(),
    ),
  );
  await settle(tester);
  final login = find.widgetWithText(FilledButton, '로그인');
  if (login.evaluate().isNotEmpty) {
    expect(find.byType(TextField), findsNWidgets(2));
    await tester.enterText(find.byType(TextField).at(0), email(role));
    await tester.enterText(find.byType(TextField).at(1), 'LocalOnly!2026');
    await tap(tester, login);
  }
  expect(find.textContaining('안녕하세요, E2E $role'), findsOneWidget);
}

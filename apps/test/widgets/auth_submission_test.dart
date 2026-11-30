import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:worship_log/core/token_storage.dart';
import 'package:worship_log/features/auth/providers/auth_provider.dart';
import 'package:worship_log/features/auth/screens/login_screen.dart';
import 'package:worship_log/features/auth/screens/register_screen.dart';

import '../support/fake_api.dart';
import '../support/widget_harness.dart';

const _email = 'member@example.com';
const _password = 'test-password';

Future<void> _fill(WidgetTester tester, {String? name}) async {
  final fields = find.byType(TextField);
  if (name != null) await tester.enterText(fields.at(0), name);
  await tester.enterText(fields.at(name == null ? 0 : 1), ' $_email ');
  await tester.enterText(fields.last, _password);
}

Future<void> _submit(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  setUp(mockSession);

  testWidgets(
    'login submits trimmed credentials and shows rejected credentials',
    (tester) async {
      final api = FakeApi.install({
        'POST auth/login': (_) =>
            jsonResponse({'message': '이메일 또는 비밀번호를 확인해 주세요.'}, statusCode: 401),
      });
      await pumpScreen(tester, const LoginScreen());
      await tester.pumpAndSettle();

      await _fill(tester);
      await _submit(tester, '로그인');

      expect(api.requests.single.data, {
        'email': _email,
        'password': _password,
      });
      expect(find.text('이메일 또는 비밀번호를 확인해 주세요.'), findsOneWidget);
      expect(await TokenStorage.getAccessToken(), isNull);
    },
  );

  testWidgets('successful login stores the session and updates auth state', (
    tester,
  ) async {
    FakeApi.install({
      'POST auth/login': (_) => jsonResponse({
        'accessToken': 'signed-in',
        'refreshToken': 'refresh',
        'user': userJson(),
      }),
    });
    final notifier = AuthNotifier(getNotificationToken: () async => null);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith((_) => notifier)],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await _fill(tester);
    await _submit(tester, '로그인');

    final container = ProviderScope.containerOf(
      tester.element(find.byType(LoginScreen)),
    );
    expect(container.read(authProvider).status, AuthStatus.authenticated);
    expect(await TokenStorage.getAccessToken(), 'signed-in');
    expect((await TokenStorage.getUser())?.email, _email);
  });

  testWidgets('registration displays the server validation message', (
    tester,
  ) async {
    FakeApi.install({
      'POST auth/register': (_) => jsonResponse({
        'message': ['비밀번호 형식을 확인해 주세요.'],
      }, statusCode: 400),
    });
    await pumpScreen(tester, const RegisterScreen());
    await tester.pumpAndSettle();

    await _fill(tester, name: '테스트 사용자');
    await _submit(tester, '가입하기');

    expect(find.text('비밀번호 형식을 확인해 주세요.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets(
    'registration submits account data and confirms email verification',
    (tester) async {
      final api = FakeApi.install({
        'POST auth/register': (_) => jsonResponse({}, statusCode: 201),
      });
      final router = GoRouter(
        initialLocation: '/register',
        routes: [
          GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
          GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );
      await tester.pumpAndSettle();

      await _fill(tester, name: ' 테스트 사용자 ');
      await _submit(tester, '가입하기');

      expect(api.requests.single.data, {
        'email': _email,
        'password': _password,
        'name': '테스트 사용자',
      });
      expect(find.text('이메일 인증'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, '확인'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
}

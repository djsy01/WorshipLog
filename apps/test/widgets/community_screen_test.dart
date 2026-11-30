import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/community/screens/community_screen.dart';

import '../support/fake_api.dart';
import '../support/fixtures.dart';
import '../support/widget_harness.dart';

void main() {
  setUp(() => mockSession('member'));

  const cases = [
    ('lists posts', 200, [postJson], '예배 이후의 나눔'),
    ('shows an empty feed', 200, [], '아직 게시글이 없어요.'),
    ('shows a load error', 500, [], '게시글을 불러오지 못했어요. 다시 시도'),
  ];

  for (final (description, status, body, message) in cases) {
    testWidgets(description, (tester) async {
      final api = FakeApi.install({
        'GET posts': (_) => jsonResponse(body, statusCode: status),
      });

      await pumpScreen(tester, const CommunityScreen());
      await tester.pumpAndSettle();

      expect(find.text(message), findsOneWidget);
      expect(api.requests, isNotEmpty);
    });
  }
}

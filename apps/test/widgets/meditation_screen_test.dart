import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/meditation/screens/meditation_screen.dart';

import '../support/fake_api.dart';
import '../support/fixtures.dart';
import '../support/widget_harness.dart';

void main() {
  setUp(() => mockSession('member'));

  const cases = [
    ('lists saved meditations', 200, [meditationJson], '오늘의 묵상 메모'),
    ('shows an empty list', 200, [], '아직 묵상 기록이 없어요.'),
    ('shows a load error', 500, [], '묵상 기록을 불러오지 못했어요. 다시 시도'),
  ];

  for (final (description, status, body, message) in cases) {
    testWidgets(description, (tester) async {
      final api = FakeApi.install({
        'GET bible/meditations': (_) => jsonResponse(body, statusCode: status),
      });

      await pumpScreen(tester, const MeditationScreen());
      await tester.pumpAndSettle();

      expect(find.text(message), findsOneWidget);
      expect(api.requests.single.path, 'bible/meditations');
    });
  }
}

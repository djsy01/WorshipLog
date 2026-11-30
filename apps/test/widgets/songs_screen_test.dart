import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/songs/screens/songs_screen.dart';

import '../support/fake_api.dart';
import '../support/fixtures.dart';
import '../support/widget_harness.dart';

void main() {
  setUp(() => mockSession('member'));

  testWidgets('typed search is debounced and replaces the original song list', (
    tester,
  ) async {
    final api = FakeApi.install({
      'GET bible/today': (_) => jsonResponse(verseJson),
      'GET songs': (request) => jsonResponse(
        request.queryParameters['search'] == '목자'
            ? [songJson]
            : [
                {'id': 'other', 'title': '처음 목록'},
              ],
      ),
    });
    await pumpScreen(tester, const Scaffold(body: SongsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('처음 목록'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '목자');
    await tester.pump(const Duration(milliseconds: 399));
    expect(
      api.requests.where((request) => request.path == 'songs'),
      hasLength(1),
    );

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(api.requests.last.queryParameters, {'search': '목자'});
    expect(find.text('목자의 노래'), findsOneWidget);
    expect(find.text('처음 목록'), findsNothing);
  });

  testWidgets('the verse card searches songs by scripture reference', (
    tester,
  ) async {
    final api = FakeApi.install({
      'GET bible/today': (_) => jsonResponse(verseJson),
      'GET songs': (request) => jsonResponse(
        request.queryParameters['search'] == '시편 23:1' ? [songJson] : [],
      ),
    });
    await pumpScreen(tester, const Scaffold(body: SongsScreen()));
    await tester.pumpAndSettle();
    expect(find.text(verseJson['content'] as String), findsOneWidget);
    expect(find.text('목자의 노래'), findsNothing);

    await tester.tap(find.text('이 말씀으로 찬양 찾기'));
    await tester.pumpAndSettle();

    expect(api.requests.last.queryParameters, {'search': '시편 23:1'});
    expect(find.text('목자의 노래'), findsOneWidget);
  });
}

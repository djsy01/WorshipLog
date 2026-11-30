import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/songs/screens/songs_screen.dart';

import '../support/fake_api.dart';
import '../support/fixtures.dart';
import '../support/widget_harness.dart';

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> _openCreate(WidgetTester tester) async {
  await pumpScreen(tester, const Scaffold(body: SongsScreen()));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('새 찬양 등록'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => mockSession('member'));

  testWidgets('scripture lookup shows a verse and fills its reference', (
    tester,
  ) async {
    final api = FakeApi.install({
      'GET bible/today': (_) => jsonResponse(verseJson),
      'GET songs': (_) => jsonResponse([]),
      'GET bible/search': (_) => jsonResponse([verseJson]),
    });
    await _openCreate(tester);
    final scripture = _field('말씀 구절');
    await tester.ensureVisible(scripture);
    await tester.enterText(scripture, '시 23:1');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(api.requests.last.queryParameters, {'ref': '시 23:1'});
    final result = find.widgetWithText(ListTile, '시편 23:1');
    expect(result, findsOneWidget);
    await tester.ensureVisible(result);
    await tester.tap(result);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(scripture).controller?.text, '시편 23:1');
  });

  testWidgets('Spotify selection fills the song, artist and tempo', (
    tester,
  ) async {
    final api = FakeApi.install({
      'GET bible/today': (_) => jsonResponse(verseJson),
      'GET songs': (_) => jsonResponse([]),
      'GET spotify/search': (_) => jsonResponse([
        {'title': 'Amazing Grace', 'artist': 'Choir', 'tempo': 92},
      ]),
    });
    await _openCreate(tester);
    await tester.enterText(_field('Spotify 검색'), 'Amazing');
    await tester.pump();
    await tester.tap(find.byTooltip('검색'));
    await tester.pumpAndSettle();

    expect(api.requests.last.queryParameters, {'q': 'Amazing'});
    expect(find.text('92 BPM'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Amazing Grace'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(_field('곡명 *')).controller?.text,
      'Amazing Grace',
    );
    expect(
      tester.widget<TextField>(_field('아티스트 / 찬양팀 *')).controller?.text,
      'Choir',
    );
    expect(tester.widget<TextField>(_field('BPM')).controller?.text, '92');
  });
}

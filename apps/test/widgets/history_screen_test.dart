import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/history/screens/history_screen.dart';

import '../support/fake_api.dart';
import '../support/fixtures.dart';
import '../support/widget_harness.dart';

void main() {
  setUp(mockSession);

  testWidgets('shows loading until history resolves, then shows empty', (
    tester,
  ) async {
    final pending = Completer<ResponseBody>();
    FakeApi.install({'GET history': (_) => pending.future});

    await pumpScreen(tester, const HistoryScreen());
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.complete(jsonResponse([]));
    await tester.pumpAndSettle();
    expect(find.text('아직 예배 기록이 없습니다.'), findsOneWidget);
  });

  testWidgets('shows the error and retries the load', (tester) async {
    var attempts = 0;
    final api = FakeApi.install({
      'GET history': (_) => ++attempts == 1
          ? jsonResponse({}, statusCode: 500)
          : jsonResponse([historyJson]),
    });

    await pumpScreen(tester, const HistoryScreen());
    await tester.pumpAndSettle();
    expect(find.text('예배 기록을 불러오지 못했습니다.'), findsOneWidget);

    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('주일 예배'), findsOneWidget);
    expect(api.requests, hasLength(2));
  });

  testWidgets('renders linked songs and deletes only after confirmation', (
    tester,
  ) async {
    var records = [historyJson];
    final api = FakeApi.install({
      'GET history': (_) => jsonResponse(records),
      'DELETE history/record-1': (_) {
        records = [];
        return jsonResponse(null, statusCode: 204);
      },
    });

    await pumpScreen(tester, const HistoryScreen());
    await tester.pumpAndSettle();
    expect(find.text('주일 예배'), findsOneWidget);
    expect(find.text('목자의 노래 A'), findsOneWidget);
    final delete = find.byTooltip('예배 기록 삭제');

    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.text('이 기록을 삭제할까요?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(api.requests.map((request) => request.method), ['GET']);
    expect(find.text('주일 예배'), findsOneWidget);

    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();
    expect(api.requests.map((request) => request.method), [
      'GET',
      'DELETE',
      'GET',
    ]);
    expect(find.text('주일 예배'), findsNothing);
    expect(find.text('아직 예배 기록이 없습니다.'), findsOneWidget);
  });
}

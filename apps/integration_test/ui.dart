import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 12),
  );
}

Future<void> tap(WidgetTester tester, Finder target) async {
  expect(target, findsOneWidget);
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await settle(tester);
}

Future<void> textTap(WidgetTester tester, String label) =>
    tap(tester, find.text(label));

Future<void> tab(WidgetTester tester, String label) =>
    tap(tester, find.widgetWithText(NavigationDestination, label));

Future<void> back(WidgetTester tester) => tap(tester, find.byType(BackButton));

Future<void> input(WidgetTester tester, String label, String value) async {
  final target = field(label);
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.enterText(target, value);
}

Future<void> screenshot(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('E2E_SCREENSHOTS')) return;
  debugPrint('E2E_SCREENSHOT $name');
  await tester.pump(const Duration(seconds: 2));
}

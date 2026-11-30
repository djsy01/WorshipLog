import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, String> userJson([String id = 'member']) => {
  'id': id,
  'name': '테스트 사용자',
  'email': 'member@example.com',
  'role': 'user',
};

void mockSession([String? userId]) {
  FlutterSecureStorage.setMockInitialValues({
    if (userId != null) ...{
      'user': jsonEncode(userJson(userId)),
      'accessToken': 'test-access',
      'refreshToken': 'test-refresh',
    },
  });
}

Future<void> pumpScreen(WidgetTester tester, Widget screen) =>
    tester.pumpWidget(ProviderScope(child: MaterialApp(home: screen)));

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/core/api_client.dart';

typedef ApiRoute = FutureOr<ResponseBody> Function(RequestOptions);

class FakeApi implements HttpClientAdapter {
  FakeApi(this.routes);

  final Map<String, ApiRoute> routes;
  final requests = <RequestOptions>[];
  final _unexpected = <String>[];

  static FakeApi install(Map<String, ApiRoute> routes) {
    final previousAdapter = dio.httpClientAdapter;
    final previousAuthHandler = onAuthFailed;
    final fake = FakeApi(routes);
    dio.httpClientAdapter = fake;
    addTearDown(() {
      dio.httpClientAdapter = previousAdapter;
      onAuthFailed = previousAuthHandler;
      expect(fake._unexpected, isEmpty, reason: 'Unhandled API requests');
    });
    return fake;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final key = '${options.method} ${options.path}';
    final route = routes[key];
    if (route != null) return route(options);
    _unexpected.add(key);
    throw StateError('Unexpected request: $key');
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(Object? body, {int statusCode = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

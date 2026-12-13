import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_week/core/api/api_client.dart';
import 'package:meal_week/core/api/api_exception.dart';

void main() {
  ApiClient client(
    MockClientHandler handler, {
    Future<void> Function()? onUnauthorized,
  }) => ApiClient(
    MockClient(handler),
    base: Uri.https('example.test'),
    onUnauthorized: onUnauthorized,
  );

  test('HTTP 404 maps to NotFoundException', () async {
    final api = client((_) async => http.Response('{}', 404));
    await expectLater(
      api.request('GET', 'plans'),
      throwsA(isA<NotFoundException>()),
    );
  });
  test('HTTP 503 retains the status', () async {
    final api = client((_) async => http.Response('{}', 503));
    await expectLater(
      api.request('GET', 'plans'),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 503)),
    );
  });
  test('socket failure is mapped to offline', () async {
    final api = client((_) async => throw const SocketException('offline'));
    await expectLater(
      api.request('GET', 'plans'),
      throwsA(isA<NoConnectionException>()),
    );
  });
  test('401 invalidates the session', () async {
    var signedOut = false;
    final api = client(
      (_) async => http.Response('{}', 401),
      onUnauthorized: () async {
        signedOut = true;
      },
    );
    await expectLater(
      api.request('GET', 'plans'),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(signedOut, isTrue);
  });
  test('malformed JSON is mapped to bad response', () async {
    final api = client((_) async => http.Response('{', 200));
    await expectLater(
      api.request('GET', 'plans'),
      throwsA(isA<BadResponseException>()),
    );
  });
}

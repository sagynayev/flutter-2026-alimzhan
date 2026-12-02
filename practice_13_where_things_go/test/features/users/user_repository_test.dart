import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:practice_13_architecture/core/api/api_client.dart';
import 'package:practice_13_architecture/core/api/api_exception.dart';
import 'package:practice_13_architecture/features/users/user_repository.dart';
import 'package:practice_13_architecture/features/users/users_cache.dart';

import '../../fakes/memory_store.dart';

HttpUserRepository repository(
  Future<http.Response> Function(http.Request) handler,
) => HttpUserRepository(
  ApiClient(MockClient(handler), MemoryStore()),
  UsersCache(directory: () async => Directory.systemTemp),
);

void main() {
  test('404 maps to NotFoundException', () async {
    final repo = repository(
      (_) async => http.Response('{"error":"gone"}', 404),
    );
    await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    repo.close();
  });

  test('500 maps to ServerException with status', () async {
    final repo = repository((_) async => http.Response('server', 500));
    await expectLater(
      repo.getById(1),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
    repo.close();
  });

  test('SocketException maps to NoConnectionException', () async {
    final repo = repository((_) async => throw const SocketException('down'));
    await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    repo.close();
  });

  test('numeric latitude is mapped to BadResponseException', () async {
    final source = jsonDecode(
      File('test/fixtures/user1.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final address = Map<String, dynamic>.from(source['address'] as Map);
    final geo = Map<String, dynamic>.from(address['geo'] as Map);
    geo['lat'] = -37.3159;
    address['geo'] = geo;
    source['address'] = address;
    final repo = repository(
      (_) async => http.Response(jsonEncode(source), 200),
    );

    await expectLater(
      repo.getById(1),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          contains('lat is not a String'),
        ),
      ),
    );
    repo.close();
  });
}

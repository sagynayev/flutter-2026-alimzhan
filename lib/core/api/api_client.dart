import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';
import 'socket_exception_stub.dart'
    if (dart.library.io) 'dart:io'
    show SocketException;

class ApiClient {
  ApiClient(
    this._client, {
    required this.base,
    this.secureStore,
    this.onUnauthorized,
    this.timeout = const Duration(seconds: 10),
  });

  factory ApiClient.standard({
    required Uri base,
    SecureStore? secureStore,
    Future<void> Function()? onUnauthorized,
  }) => ApiClient(
    http.Client(),
    base: base,
    secureStore: secureStore,
    onUnauthorized: onUnauthorized,
  );

  final http.Client _client;
  final Uri base;
  final SecureStore? secureStore;
  final Future<void> Function()? onUnauthorized;
  final Duration timeout;

  Future<Object?> request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Set<int> expected = const {200},
  }) async {
    final uri = base.resolve(path).replace(queryParameters: query);
    final abort = Completer<void>();
    final watch = Stopwatch()..start();
    int? status;
    try {
      final request = http.AbortableRequest(
        method,
        uri,
        abortTrigger: abort.future,
      );
      final token = await secureStore?.readToken();
      request.headers['Accept'] = 'application/json';
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final response = await (() async {
        return http.Response.fromStream(await _client.send(request));
      })().timeout(timeout);
      status = response.statusCode;
      if (status == 401) {
        await onUnauthorized?.call();
        throw const UnauthorizedException();
      }
      if (status == 404) throw const NotFoundException();
      if (status >= 500) throw ServerException(status);
      if (!expected.contains(status)) {
        throw BadResponseException('HTTP $status on ${uri.path}');
      }
      if (method == 'DELETE' || status == 204) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (error) {
      throw BadResponseException('${uri.path}: ${error.message}');
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      abort.complete();
      if (kDebugMode) {
        log(
          '$method ${uri.path} ${status ?? 'no response'} in ${watch.elapsedMilliseconds} ms',
          name: 'api',
        );
      }
    }
  }

  void close() => _client.close();

  static BadResponseException invalidField(String resource, String field) {
    final detail = '$resource: invalid $field';
    if (kDebugMode) log(detail, name: 'api');
    return BadResponseException(detail);
  }
}

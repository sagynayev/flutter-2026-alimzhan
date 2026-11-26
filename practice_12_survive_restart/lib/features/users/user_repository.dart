import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

class UserRepository {
  UserRepository(this._api, this._cache);
  final ApiClient _api;
  final UsersCache _cache;

  User _user(dynamic value, String path) {
    try {
      return User.fromJson(value as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('$path: $error');
    } on FormatException catch (error) {
      throw BadResponseException('$path: $error');
    }
  }

  Future<({List<User> items, bool fromCache})> getAll() async {
    try {
      final data = await _api.request(
        http.Request('GET', Uri.https(_api.host, '/users')),
      );
      if (data is! List) {
        throw const BadResponseException('users: expected a list');
      }
      final items = data.map((item) => _user(item, 'users')).toList();
      try {
        await _cache.save(items);
      } on FileSystemException {
        // A full disk must not hide a successful network response.
      }
      return (items: items, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<User> getById(int id) async {
    final path = '/users/$id';
    return _user(
      await _api.request(http.Request('GET', Uri.https(_api.host, path))),
      path,
    );
  }

  Future<User> create(User draft) async {
    final request = http.Request('POST', Uri.https(_api.host, '/users'))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(draft.toJson());
    return _user(await _api.request(request, expected: 201), 'POST users');
  }

  void close() => _api.close();
}

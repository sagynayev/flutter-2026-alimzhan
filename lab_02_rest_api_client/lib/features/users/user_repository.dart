import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
  void close();
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  User _user(dynamic value, String path) {
    try {
      return User.fromJson(value as Map<String, dynamic>);
    } on TypeError {
      throw BadResponseException(
        '$path: lat is not a String or another field has the wrong type',
      );
    } on FormatException catch (error) {
      throw BadResponseException('$path: ${error.message}');
    }
  }

  @override
  Future<UsersResult> getAll() async {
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
        // The list is still valid when the device cannot update its cache.
      }
      return (items: items, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async {
    final path = '/users/$id';
    return _user(
      await _api.request(http.Request('GET', Uri.https(_api.host, path))),
      path,
    );
  }

  @override
  Future<User> create(User draft) async {
    final request = http.Request('POST', Uri.https(_api.host, '/users'))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(draft.toJson());
    return _user(await _api.request(request, expected: 201), 'POST users');
  }

  @override
  void close() => _api.close();
}

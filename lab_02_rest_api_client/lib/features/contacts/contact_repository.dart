import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import 'contact.dart';

abstract interface class ContactRepository {
  Future<List<Contact>> getAll();
  Future<Contact> create(Contact contact);
  Future<Contact> update(Contact contact);
  Future<void> delete(String id);
}

class HttpContactRepository implements ContactRepository {
  HttpContactRepository(this._api, this._base);
  final ApiClient _api;
  final Uri _base;

  Uri _uri([String? id]) =>
      _base.resolve(id == null ? 'contacts' : 'contacts/$id');

  @override
  Future<List<Contact>> getAll() async {
    final data = await _api.request(http.Request('GET', _uri())) as List;
    return data
        .map((item) => Contact.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Contact> create(Contact contact) async {
    final request = http.Request('POST', _uri())
      ..headers['Content-Type'] = 'application/json'
      ..body = _encode(contact);
    final data = await _api.request(request, expected: 201);
    return Contact.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<Contact> update(Contact contact) async {
    final request = http.Request('PUT', _uri(contact.id))
      ..headers['Content-Type'] = 'application/json'
      ..body = _encode(contact);
    final data = await _api.request(request);
    return Contact.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> delete(String id) async {
    await _api.request(http.Request('DELETE', _uri(id)));
  }

  String _encode(Contact contact) => jsonEncode(contact.toJson());
}

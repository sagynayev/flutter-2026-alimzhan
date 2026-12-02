import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:practice_13_architecture/features/users/user.dart';

void main() {
  final json = jsonDecode(
    File('test/fixtures/user1.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('real JSON parses nested address and double latitude', () {
    final user = User.fromJson(json);
    expect(user.name, 'Leanne Graham');
    expect(user.address.city, 'Gwenborough');
    expect(user.address.geo.lat, -37.3159);
    expect(user.address.geo.lat, isA<double>());
  });

  test('wrong id type breaks the declared JSON contract', () {
    expect(
      () => User.fromJson({...json, 'id': '1'}),
      throwsA(isA<TypeError>()),
    );
  });

  test('JSON round trip preserves every field', () {
    final user = User.fromJson(json);
    expect(User.fromJson(user.toJson()).toJson(), json);
  });
}

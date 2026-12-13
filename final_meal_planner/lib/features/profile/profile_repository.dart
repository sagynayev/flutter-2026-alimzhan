import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/secure_store.dart';

class ProfileRepository {
  const ProfileRepository(this.preferences, this._store);
  final SharedPreferencesAsync preferences;
  final SecureStore _store;

  Future<bool> hasSession() async => await _store.readToken() != null;

  Future<void> signIn() async {
    final random = Random.secure();
    final token = List.generate(
      24,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _store.saveToken(token);
  }

  Future<void> signOut() => _store.clear();
  Future<bool> dark() async => await preferences.getBool('dark') ?? false;
  Future<String> ingredient() async =>
      await preferences.getString('ingredient') ?? 'chicken breast';
  Future<void> setDark(bool value) => preferences.setBool('dark', value);
  Future<void> setIngredient(String value) =>
      preferences.setString('ingredient', value);
}

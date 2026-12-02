// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  // The public parameter keeps the private field hidden outside this library.
  SettingsModel(
    this._prefs, {
    required this._darkMode,
    this._cityFilter,
    String? developerHost,
  }) : _developerHost = developerHost;
  final SharedPreferencesAsync _prefs;
  bool _darkMode;
  String? _cityFilter;
  String? _developerHost;
  bool get darkMode => _darkMode;
  String? get cityFilter => _cityFilter;
  String? get developerHost => _developerHost;

  Future<void> setDark(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    _cityFilter = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', value);
    }
  }

  Future<void> setDeveloperHost(String? value) async {
    final cleaned = value?.trim();
    _developerHost = cleaned == null || cleaned.isEmpty ? null : cleaned;
    notifyListeners();
    if (_developerHost case final host?) {
      await _prefs.setString('developerHost', host);
    } else {
      await _prefs.remove('developerHost');
    }
  }
}

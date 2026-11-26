import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required this._darkMode, this._cityFilter});
  final SharedPreferencesAsync _prefs;
  bool _darkMode;
  String? _cityFilter;
  bool get darkMode => _darkMode;
  String? get cityFilter => _cityFilter;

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
}

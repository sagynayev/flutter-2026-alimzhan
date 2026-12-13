import 'package:shared_preferences/shared_preferences.dart';

class TextStore {
  const TextStore(this.name);
  final String name;

  Future<String?> read() => SharedPreferencesAsync().getString(name);
  Future<void> write(String text) =>
      SharedPreferencesAsync().setString(name, text);
}

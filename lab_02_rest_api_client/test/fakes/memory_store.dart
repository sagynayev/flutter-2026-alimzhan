import 'package:lab_02_rest_api_client/core/storage/secure_store.dart';

class MemoryStore extends SecureStore {
  String? token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}

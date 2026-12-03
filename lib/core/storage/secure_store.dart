import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  const SecureStore({this.key = 'atlas.session'});
  final String key;
  static const _storage = FlutterSecureStorage();
  Future<String?> readToken() => _storage.read(key: key);
  Future<void> saveToken(String token) =>
      _storage.write(key: key, value: token);
  Future<void> clear() => _storage.delete(key: key);
}

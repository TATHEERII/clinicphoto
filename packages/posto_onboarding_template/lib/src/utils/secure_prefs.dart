import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurePrefs {
  static const SecurePrefs _instance = SecurePrefs._();
  static SecurePrefs get instance => _instance;

  const SecurePrefs._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getString(String key) => _storage.read(key: key);
  Future<bool> setString(String key, String value) =>
      _storage.write(key: key, value: value).then((_) => true);

  Future<int?> getInt(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null) return null;
    return int.tryParse(raw);
  }

  Future<bool> setInt(String key, int value) =>
      _storage.write(key: key, value: value.toString()).then((_) => true);

  Future<bool?> getBool(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null) return null;
    return raw == 'true';
  }

  Future<bool> setBool(String key, bool value) => _storage
      .write(key: key, value: value ? 'true' : 'false')
      .then((_) => true);

  Future<double?> getDouble(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null) return null;
    return double.tryParse(raw);
  }

  Future<bool> setDouble(String key, double value) =>
      _storage.write(key: key, value: value.toString()).then((_) => true);

  Future<void> remove(String key) => _storage.delete(key: key);
  Future<void> clear() => _storage.deleteAll();
}

import 'package:get_storage/get_storage.dart';

class TokenStorage {
  TokenStorage(this._box);

  static const _tokenKey = 'auth-token';
  final GetStorage _box;

  String? getToken() => _box.read<String>(_tokenKey);

  Future<void> saveToken(String token) async {
    await _box.write(_tokenKey, token);
  }

  Future<void> clearToken() async {
    await _box.remove(_tokenKey);
  }
}

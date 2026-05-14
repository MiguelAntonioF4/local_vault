import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static const String _keyToken = 'auth_token';

  // Usa Keychain no iOS e Keystore no Android
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  /// Salva o token de autenticação de forma segura
  Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  /// Recupera o token salvo; retorna null se não existir
  Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  /// Remove o token do armazenamento seguro
  Future<void> deleteToken() async {
    await _storage.delete(key: _keyToken);
  }

  /// Verifica se existe um token salvo
  Future<bool> hasToken() async {
    final token = await _storage.read(key: _keyToken);
    return token != null && token.isNotEmpty;
  }
}
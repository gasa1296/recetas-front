import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Contrato abstracto para el almacenamiento y persistencia de credenciales de sesión.
/// Cumple con el Principio de Inversión de Dependencias (DIP) y Segregación de Interfaces (ISP).
abstract class IAuthStorage {
  Future<String?> getToken();
  Future<void> saveToken(String token);
  Future<void> clearToken();

  Future<String?> getUserJson();
  Future<void> saveUserJson(String userJson);
  Future<void> clearUser();

  Future<String?> getSignaturePin();
  Future<void> saveSignaturePin(String pin);
  Future<void> clearSignaturePin();

  Future<void> clearAll();
}

/// Implementación de alta seguridad basada en Keystore (Android) y Keychain (iOS).
/// Encripta tokens de sesión y PII de facultativos en reposo con migración automática desde SharedPreferences.
class SecureAuthStorage implements IAuthStorage {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _pinKey = 'auth_signature_pin';

  final FlutterSecureStorage _secureStorage;
  final bool allowInsecureFallback;

  SecureAuthStorage({
    FlutterSecureStorage? secureStorage,
    this.allowInsecureFallback = false,
  }) : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(resetOnError: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  @override
  Future<String?> getToken() async {
    try {
      final token = await _secureStorage.read(key: _tokenKey);
      if (token != null) return token;

      // Migración transparente si existía token previo en SharedPreferences sin cifrar
      final prefs = await SharedPreferences.getInstance();
      final legacyToken = prefs.getString(_tokenKey);
      if (legacyToken != null) {
        await _secureStorage.write(key: _tokenKey, value: legacyToken);
        await prefs.remove(_tokenKey);
        return legacyToken;
      }
      return null;
    } catch (_) {
      if (!allowInsecureFallback) {
        return null;
      }
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    }
  }

  @override
  Future<void> saveToken(String token) async {
    try {
      await _secureStorage.write(key: _tokenKey, value: token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    } catch (_) {
      if (!allowInsecureFallback) {
        rethrow;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    }
  }

  @override
  Future<void> clearToken() async {
    try {
      await _secureStorage.delete(key: _tokenKey);
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  @override
  Future<String?> getUserJson() async {
    try {
      final user = await _secureStorage.read(key: _userKey);
      if (user != null) return user;

      final prefs = await SharedPreferences.getInstance();
      final legacyUser = prefs.getString(_userKey);
      if (legacyUser != null) {
        await _secureStorage.write(key: _userKey, value: legacyUser);
        await prefs.remove(_userKey);
        return legacyUser;
      }
      return null;
    } catch (_) {
      if (!allowInsecureFallback) {
        return null;
      }
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_userKey);
    }
  }

  @override
  Future<void> saveUserJson(String userJson) async {
    try {
      await _secureStorage.write(key: _userKey, value: userJson);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
    } catch (_) {
      if (!allowInsecureFallback) {
        rethrow;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, userJson);
    }
  }

  @override
  Future<void> clearUser() async {
    try {
      await _secureStorage.delete(key: _userKey);
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  @override
  Future<String?> getSignaturePin() async {
    try {
      return await _secureStorage.read(key: _pinKey);
    } catch (_) {
      if (!allowInsecureFallback) return null;
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_pinKey);
    }
  }

  @override
  Future<void> saveSignaturePin(String pin) async {
    try {
      await _secureStorage.write(key: _pinKey, value: pin);
    } catch (_) {
      if (!allowInsecureFallback) rethrow;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pinKey, pin);
    }
  }

  @override
  Future<void> clearSignaturePin() async {
    try {
      await _secureStorage.delete(key: _pinKey);
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
  }

  @override
  Future<void> clearAll() async {
    try {
      await _secureStorage.deleteAll();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_pinKey);
  }
}

/// Implementación concreta basada en SharedPreferences (mantenida por compatibilidad).
class SharedPrefsAuthStorage implements IAuthStorage {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _pinKey = 'auth_signature_pin';

  @override
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  @override
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  @override
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  @override
  Future<String?> getUserJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userKey);
  }

  @override
  Future<void> saveUserJson(String userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, userJson);
  }

  @override
  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  @override
  Future<String?> getSignaturePin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey);
  }

  @override
  Future<void> saveSignaturePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  @override
  Future<void> clearSignaturePin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
  }

  @override
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_pinKey);
  }
}

/// Implementación en memoria para pruebas automatizadas sin dependencia de plugins de plataforma.
class InMemoryAuthStorage implements IAuthStorage {
  String? _token;
  String? _userJson;
  String? _signaturePin;

  InMemoryAuthStorage({
    String? initialToken,
    String? initialUserJson,
    String? initialSignaturePin,
  })  : _token = initialToken,
        _userJson = initialUserJson,
        _signaturePin = initialSignaturePin;

  @override
  Future<String?> getToken() async => _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<void> clearToken() async => _token = null;

  @override
  Future<String?> getUserJson() async => _userJson;

  @override
  Future<void> saveUserJson(String userJson) async => _userJson = userJson;

  @override
  Future<void> clearUser() async => _userJson = null;

  @override
  Future<String?> getSignaturePin() async => _signaturePin;

  @override
  Future<void> saveSignaturePin(String pin) async => _signaturePin = pin;

  @override
  Future<void> clearSignaturePin() async => _signaturePin = null;

  @override
  Future<void> clearAll() async {
    _token = null;
    _userJson = null;
    _signaturePin = null;
  }
}

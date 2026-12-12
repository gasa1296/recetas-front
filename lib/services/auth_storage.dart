import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Contrato segregado para persistencia de sesión (token y perfil redactado).
abstract class ISessionStorage {
  Future<String?> getToken();
  Future<void> saveToken(String token);
  Future<void> clearToken();

  Future<String?> getUserJson();
  Future<void> saveUserJson(String userJson);
  Future<void> clearUser();

  Future<void> clearSession();
}

/// Contrato segregado para el PIN local de firma médica con hash + salt y bloqueo temporal.
abstract class ISignaturePinStorage {
  Future<bool> hasSignaturePin();
  Future<void> saveSignaturePin(String pin);
  Future<bool> verifySignaturePin(String pin);
  Future<void> clearSignaturePin();
  Future<Duration?> getPinLockoutRemaining();
  Future<int> getFailedPinAttempts();
}

/// Contrato compuesto para compatibilidad con inyección de dependencias unificada.
abstract class IAuthStorage implements ISessionStorage, ISignaturePinStorage {
  Future<void> clearAll();
}

/// Utilidad criptográfica PBKDF2-HMAC-SHA256 con salt aleatorio y comparación en tiempo constante.
class SignaturePinHasher {
  SignaturePinHasher._();

  static const int iterations = 10000;
  static const int keyLength = 32;
  static const String prefix = 'pbkdf2_sha256';
  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(minutes: 5);

  static String hashPin(String pin) {
    final random = Random.secure();
    final salt = Uint8List.fromList(List<int>.generate(16, (_) => random.nextInt(256)));
    final derived = _pbkdf2HmacSha256(utf8.encode(pin), salt, iterations, keyLength);
    return '$prefix\$$iterations\$${base64Encode(salt)}\$${base64Encode(derived)}';
  }

  static bool verifyPin(String pin, String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 4 || parts[0] != prefix) {
      return false;
    }

    final iter = int.tryParse(parts[1]);
    if (iter == null || iter <= 0) return false;

    try {
      final salt = base64Decode(parts[2]);
      final expected = base64Decode(parts[3]);
      final actual = _pbkdf2HmacSha256(utf8.encode(pin), Uint8List.fromList(salt), iter, expected.length);
      return _constantTimeEquals(actual, expected);
    } catch (_) {
      return false;
    }
  }

  static Uint8List _pbkdf2HmacSha256(
    List<int> password,
    Uint8List salt,
    int iterationCount,
    int dkLen,
  ) {
    final hmac = Hmac(sha256, password);
    const hashLen = 32;
    final numBlocks = (dkLen + hashLen - 1) ~/ hashLen;
    final out = Uint8List(numBlocks * hashLen);

    for (int block = 1; block <= numBlocks; block++) {
      final blockBytes = Uint8List(salt.length + 4)
        ..setAll(0, salt)
        ..[salt.length] = (block >> 24) & 0xff
        ..[salt.length + 1] = (block >> 16) & 0xff
        ..[salt.length + 2] = (block >> 8) & 0xff
        ..[salt.length + 3] = block & 0xff;

      var u = Uint8List.fromList(hmac.convert(blockBytes).bytes);
      final t = Uint8List.fromList(u);

      for (int i = 1; i < iterationCount; i++) {
        u = Uint8List.fromList(hmac.convert(u).bytes);
        for (int j = 0; j < hashLen; j++) {
          t[j] ^= u[j];
        }
      }

      out.setAll((block - 1) * hashLen, t);
    }

    return out.sublist(0, dkLen);
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

/// Implementación de alta seguridad basada en Keystore (Android) y Keychain (iOS).
class SecureAuthStorage implements IAuthStorage {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _pinKey = 'auth_signature_pin';
  static const String _pinAttemptsKey = 'auth_signature_pin_attempts';
  static const String _pinLockUntilKey = 'auth_signature_pin_lock_until';

  final FlutterSecureStorage _secureStorage;
  final bool allowInsecureFallback;

  SecureAuthStorage({
    FlutterSecureStorage? secureStorage,
    this.allowInsecureFallback = false,
  }) : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(resetOnError: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.unlocked_this_device),
            );

  @override
  Future<String?> getToken() async {
    try {
      final token = await _secureStorage.read(key: _tokenKey);
      if (token != null) return token;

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
  Future<void> clearSession() async {
    await clearToken();
    await clearUser();
  }

  @override
  Future<bool> hasSignaturePin() async {
    final stored = await _readPinHash();
    return stored != null && stored.trim().isNotEmpty;
  }

  @override
  Future<void> saveSignaturePin(String pin) async {
    final hashed = SignaturePinHasher.hashPin(pin);
    try {
      await _secureStorage.write(key: _pinKey, value: hashed);
      await _resetLockout();
    } catch (_) {
      if (!allowInsecureFallback) rethrow;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pinKey, hashed);
      await _resetLockout();
    }
  }

  @override
  Future<bool> verifySignaturePin(String pin) async {
    final remaining = await getPinLockoutRemaining();
    if (remaining != null) {
      return false;
    }

    final stored = await _readPinHash();
    if (stored == null || stored.isEmpty) {
      return false;
    }

    final valid = SignaturePinHasher.verifyPin(pin, stored);
    if (valid) {
      await _resetLockout();
      return true;
    }

    final attempts = await getFailedPinAttempts() + 1;
    await _writeSecureOrFallback(_pinAttemptsKey, attempts.toString());
    if (attempts >= SignaturePinHasher.maxFailedAttempts) {
      final untilMs = DateTime.now().add(SignaturePinHasher.lockoutDuration).millisecondsSinceEpoch;
      await _writeSecureOrFallback(_pinLockUntilKey, untilMs.toString());
    }
    return false;
  }

  @override
  Future<void> clearSignaturePin() async {
    try {
      await _secureStorage.delete(key: _pinKey);
      await _resetLockout();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
    await prefs.remove(_pinAttemptsKey);
    await prefs.remove(_pinLockUntilKey);
  }

  @override
  Future<Duration?> getPinLockoutRemaining() async {
    final raw = await _readSecureOrFallback(_pinLockUntilKey);
    if (raw == null) return null;
    final untilMs = int.tryParse(raw);
    if (untilMs == null) return null;
    final diff = DateTime.fromMillisecondsSinceEpoch(untilMs).difference(DateTime.now());
    if (diff.isNegative || diff == Duration.zero) {
      await _resetLockout();
      return null;
    }
    return diff;
  }

  @override
  Future<int> getFailedPinAttempts() async {
    final raw = await _readSecureOrFallback(_pinAttemptsKey);
    return int.tryParse(raw ?? '') ?? 0;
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
    await prefs.remove(_pinAttemptsKey);
    await prefs.remove(_pinLockUntilKey);
  }

  Future<String?> _readPinHash() async => _readSecureOrFallback(_pinKey);

  Future<String?> _readSecureOrFallback(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } catch (_) {
      if (!allowInsecureFallback) return null;
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    }
  }

  Future<void> _writeSecureOrFallback(String key, String value) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (_) {
      if (!allowInsecureFallback) rethrow;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    }
  }

  Future<void> _resetLockout() async {
    try {
      await _secureStorage.delete(key: _pinAttemptsKey);
      await _secureStorage.delete(key: _pinLockUntilKey);
    } catch (_) {}
    if (allowInsecureFallback) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pinAttemptsKey);
      await prefs.remove(_pinLockUntilKey);
    }
  }
}

/// Implementación en memoria para pruebas automatizadas sin dependencia de plugins de plataforma.
class InMemoryAuthStorage implements IAuthStorage {
  String? _token;
  String? _userJson;
  String? _signaturePinHash;
  int _failedAttempts = 0;
  DateTime? _lockUntil;

  InMemoryAuthStorage({
    String? initialToken,
    String? initialUserJson,
    String? initialSignaturePin,
  })  : _token = initialToken,
        _userJson = initialUserJson,
        _signaturePinHash = initialSignaturePin != null
            ? SignaturePinHasher.hashPin(initialSignaturePin)
            : null;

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
  Future<void> clearSession() async {
    _token = null;
    _userJson = null;
  }

  @override
  Future<bool> hasSignaturePin() async => _signaturePinHash != null && _signaturePinHash!.isNotEmpty;

  @override
  Future<void> saveSignaturePin(String pin) async {
    _signaturePinHash = SignaturePinHasher.hashPin(pin);
    _failedAttempts = 0;
    _lockUntil = null;
  }

  @override
  Future<bool> verifySignaturePin(String pin) async {
    final remaining = await getPinLockoutRemaining();
    if (remaining != null) {
      return false;
    }
    if (_signaturePinHash == null) return false;
    final ok = SignaturePinHasher.verifyPin(pin, _signaturePinHash!);
    if (ok) {
      _failedAttempts = 0;
      _lockUntil = null;
      return true;
    }
    _failedAttempts++;
    if (_failedAttempts >= SignaturePinHasher.maxFailedAttempts) {
      _lockUntil = DateTime.now().add(SignaturePinHasher.lockoutDuration);
    }
    return false;
  }

  @override
  Future<void> clearSignaturePin() async {
    _signaturePinHash = null;
    _failedAttempts = 0;
    _lockUntil = null;
  }

  @override
  Future<Duration?> getPinLockoutRemaining() async {
    if (_lockUntil == null) return null;
    final diff = _lockUntil!.difference(DateTime.now());
    if (diff.isNegative || diff == Duration.zero) {
      _lockUntil = null;
      _failedAttempts = 0;
      return null;
    }
    return diff;
  }

  @override
  Future<int> getFailedPinAttempts() async => _failedAttempts;

  @override
  Future<void> clearAll() async {
    _token = null;
    _userJson = null;
    _signaturePinHash = null;
    _failedAttempts = 0;
    _lockUntil = null;
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/config/api_config.dart';
import 'package:front/services/auth_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingSecureStorage extends FlutterSecureStorage {
  const _FailingSecureStorage();

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    throw PlatformException(code: 'KEYSTORE_UNAVAILABLE');
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    throw PlatformException(code: 'KEYSTORE_UNAVAILABLE');
  }
}

void main() {
  group('Security Hardening Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('SecureAuthStorage does not write plaintext tokens to SharedPreferences on error by default', () async {
      final storage = SecureAuthStorage(
        secureStorage: const _FailingSecureStorage(),
      );

      await expectLater(
        () => storage.saveToken('secret_bearer_token'),
        throwsA(isA<PlatformException>()),
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_token'), isNull);
      expect(await storage.getToken(), isNull);
    });

    test('ApiConfig.validateReleaseUrl rejects cleartext http in release mode', () {
      expect(
        () => ApiConfig.validateReleaseUrl('http://api.example.com/api', isRelease: true),
        throwsStateError,
      );
      expect(
        ApiConfig.validateReleaseUrl('https://api.example.com/api', isRelease: true),
        'https://api.example.com/api',
      );
      expect(
        ApiConfig.validateReleaseUrl('http://localhost:8000/api', isRelease: false),
        'http://localhost:8000/api',
      );
    });
  });
}

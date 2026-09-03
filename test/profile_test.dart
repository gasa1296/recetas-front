import 'package:flutter_test/flutter_test.dart';
import 'package:front/models/profile.dart';

void main() {
  group('Profile Model Tests', () {
    test('parses saved_signature and handles hasSavedSignature getter', () {
      final jsonWithSig = {
        'first_name': 'Carlos',
        'last_name': 'Mendoza',
        'identification': 'V-12345678',
        'email': 'carlos@example.com',
        'saved_signature': 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
        'phone': ['0414-1234567'],
      };

      final profile = Profile.fromJson(jsonWithSig);

      expect(profile.firstName, 'Carlos');
      expect(profile.lastName, 'Mendoza');
      expect(profile.savedSignature, isNotNull);
      expect(profile.hasSavedSignature, isTrue);

      final exported = profile.toJson();
      expect(exported['saved_signature'], profile.savedSignature);

      final cleared = profile.copyWith(savedSignature: '');
      expect(cleared.hasSavedSignature, isFalse);
    });

    test('handles profile without saved_signature', () {
      final jsonNoSig = {
        'first_name': 'Ana',
        'last_name': 'Perez',
        'email': 'ana@example.com',
      };

      final profile = Profile.fromJson(jsonNoSig);
      expect(profile.savedSignature, isNull);
      expect(profile.hasSavedSignature, isFalse);
    });
  });
}

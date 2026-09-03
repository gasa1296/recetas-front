import 'package:flutter_test/flutter_test.dart';
import 'package:front/services/api_service.dart';

void main() {
  group('ApiException and Validation Errors Tests', () {
    test('formats validation_failed error with fields and messages in toString', () {
      final exception = ApiException(
        'validation_failed',
        statusCode: 422,
        errors: {
          'first_name': ['The first name field is required.'],
          'email': ['The email field is required.', 'The email must be valid.'],
          'diagnostic': ['The diagnostic field is required.'],
        },
      );

      expect(exception.isValidationError, isTrue);
      expect(exception.fieldErrors.length, 3);
      expect(exception.fieldErrors['first_name'], ['The first name field is required.']);
      expect(exception.fieldErrors['email']!.length, 2);

      final str = exception.toString();
      expect(str, contains('Error de validación (validation_failed)'));
      expect(str, contains('Campos incorrectos:'));
      expect(str, contains('Nombre (first_name): The first name field is required.'));
      expect(str, contains('Correo electrónico (email): The email field is required.'));
      expect(str, contains('Diagnóstico (diagnostic): The diagnostic field is required.'));
    });

    test('handles validation_failed message without errors object', () {
      final exception = ApiException(
        'validation_failed',
        statusCode: 422,
      );

      expect(exception.isValidationError, isTrue);
      expect(exception.toString(), contains('Error de validación (validation_failed)'));
    });

    test('preserves normal non-validation error messages', () {
      final exception = ApiException(
        'Record not found',
        statusCode: 404,
      );

      expect(exception.isValidationError, isFalse);
      expect(exception.toString(), 'Record not found');
    });

    test('formats nested fields properly', () {
      final exception = ApiException(
        'Validation failed',
        statusCode: 422,
        errors: {
          'medicaments.0.dosage': ['The dosage field is required.'],
        },
      );

      final str = exception.toString();
      expect(str, contains('Dosis (medicaments.0.dosage)'));
    });
  });
}

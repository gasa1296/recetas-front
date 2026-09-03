import 'package:flutter_test/flutter_test.dart';
import 'package:front/models/appointment.dart';

void main() {
  group('Appointment Model Tests', () {
    test('parses json correctly and handles status getters', () {
      final json = {
        'id': 1,
        'user_id': 10,
        'patient_id': 20,
        'room_id': 5,
        'starts_at': '2026-09-10T09:00:00Z',
        'ends_at': '2026-09-10T09:30:00Z',
        'reason': 'Dolor de garganta',
        'status': 'in_consultation',
        'notes': 'Revisar amígdalas',
        'reminder_channel': 'email',
        'reminder_enabled': true,
        'patient': {
          'id': 20,
          'first_name': 'Juan',
          'last_name': 'Perez',
          'identification': 'V-12345678',
        },
      };

      final appointment = Appointment.fromJson(json);

      expect(appointment.id, 1);
      expect(appointment.userId, 10);
      expect(appointment.patientId, 20);
      expect(appointment.roomId, 5);
      expect(appointment.reason, 'Dolor de garganta');
      expect(appointment.status, 'in_consultation');
      expect(appointment.isInConsultation, isTrue);
      expect(appointment.isScheduled, isFalse);
      expect(appointment.prettyStatus, 'En consulta');
      expect(appointment.reminderEnabled, isTrue);
      expect(appointment.patient?.firstName, 'Juan');
      expect(appointment.patient?.lastName, 'Perez');
    });

    test('toJson serializes required and present attributes', () {
      final appointment = Appointment(
        id: 2,
        patientId: 25,
        roomId: 3,
        startsAt: DateTime(2026, 9, 15, 10, 0),
        endsAt: DateTime(2026, 9, 15, 10, 30),
        reason: 'Control semestral',
        status: 'scheduled',
      );

      final json = appointment.toJson();

      expect(json['id'], 2);
      expect(json['patient_id'], 25);
      expect(json['room_id'], 3);
      expect(json['status'], 'scheduled');
      expect(json['reason'], 'Control semestral');
    });

    test('copyWith produces updated instance without modifying original', () {
      final original = Appointment(
        id: 3,
        status: 'scheduled',
        reason: 'Consulta inicial',
      );

      final updated = original.copyWith(
        status: 'completed',
        reason: 'Consulta finalizada con éxito',
      );

      expect(original.status, 'scheduled');
      expect(original.isCompleted, isFalse);

      expect(updated.id, 3);
      expect(updated.status, 'completed');
      expect(updated.isCompleted, isTrue);
      expect(updated.reason, 'Consulta finalizada con éxito');
    });
  });
}

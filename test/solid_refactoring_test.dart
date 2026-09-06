import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/models/prescription_status.dart';
import 'package:front/models/appointment_status.dart';
import 'package:front/models/examination_status.dart';
import 'package:front/models/prescription.dart';
import 'package:front/models/patient.dart';
import 'package:front/models/medicament.dart';
import 'package:front/services/auth_storage.dart';
import 'package:front/services/api_service.dart';
import 'package:front/screens/prescriptions/widgets/prescription_status_badge.dart';
import 'package:front/screens/prescriptions/widgets/prescription_vitals_summary.dart';
import 'package:front/screens/prescriptions/widgets/prescription_patient_card.dart';
import 'package:front/screens/prescriptions/widgets/prescription_medicaments_card.dart';

void main() {
  group('SOLID Domain Enums: PrescriptionStatus', () {
    test('maps integer codes correctly and provides fallback', () {
      expect(PrescriptionStatus.fromCode(0), PrescriptionStatus.draft);
      expect(PrescriptionStatus.fromCode(1), PrescriptionStatus.active);
      expect(PrescriptionStatus.fromCode(2), PrescriptionStatus.partiallyDispensed);
      expect(PrescriptionStatus.fromCode(3), PrescriptionStatus.fullyDispensed);
      expect(PrescriptionStatus.fromCode(4), PrescriptionStatus.expired);
      expect(PrescriptionStatus.fromCode(5), PrescriptionStatus.nulled);
      expect(PrescriptionStatus.fromCode(999), PrescriptionStatus.draft);
      expect(PrescriptionStatus.fromCode(null), PrescriptionStatus.draft);
    });

    test('state transition predicates enforce business invariants', () {
      expect(PrescriptionStatus.draft.canBeEdited, isTrue);
      expect(PrescriptionStatus.active.canBeEdited, isFalse);
      expect(PrescriptionStatus.nulled.canBeEdited, isFalse);

      expect(PrescriptionStatus.draft.canBeFinished, isTrue);
      expect(PrescriptionStatus.active.canBeFinished, isFalse);

      expect(PrescriptionStatus.active.canBeNulled, isTrue);
      expect(PrescriptionStatus.draft.canBeNulled, isTrue);
      expect(PrescriptionStatus.nulled.canBeNulled, isFalse);

      expect(PrescriptionStatus.active.canBePrinted, isTrue);
      expect(PrescriptionStatus.partiallyDispensed.canBePrinted, isTrue);
      expect(PrescriptionStatus.fullyDispensed.canBePrinted, isTrue);
      expect(PrescriptionStatus.draft.canBePrinted, isFalse);
      expect(PrescriptionStatus.nulled.canBePrinted, isFalse);
    });

    test('provides UI styling attributes', () {
      for (final status in PrescriptionStatus.values) {
        expect(status.label.isNotEmpty, isTrue);
        expect(status.color, isNotNull);
        expect(status.backgroundColor, isNotNull);
      }
    });
  });

  group('SOLID Domain Enums: AppointmentStatus & ExaminationStatus', () {
    test('AppointmentStatus parses string keys with fallback', () {
      expect(AppointmentStatus.fromValue('scheduled'), AppointmentStatus.scheduled);
      expect(AppointmentStatus.fromValue('confirmed'), AppointmentStatus.confirmed);
      expect(AppointmentStatus.fromValue('in_waiting_room'), AppointmentStatus.inWaitingRoom);
      expect(AppointmentStatus.fromValue('in_consultation'), AppointmentStatus.inConsultation);
      expect(AppointmentStatus.fromValue('completed'), AppointmentStatus.completed);
      expect(AppointmentStatus.fromValue('cancelled'), AppointmentStatus.cancelled);
      expect(AppointmentStatus.fromValue('no_show'), AppointmentStatus.noShow);
      expect(AppointmentStatus.fromValue('unknown'), AppointmentStatus.scheduled);
      expect(AppointmentStatus.fromValue(null), AppointmentStatus.scheduled);
    });

    test('ExaminationStatus parses string keys with fallback', () {
      expect(ExaminationStatus.fromValue('pending'), ExaminationStatus.pending);
      expect(ExaminationStatus.fromValue('completed'), ExaminationStatus.completed);
      expect(ExaminationStatus.fromValue('reviewed'), ExaminationStatus.reviewed);
      expect(ExaminationStatus.fromValue('other'), ExaminationStatus.pending);
      expect(ExaminationStatus.fromValue(null), ExaminationStatus.pending);
    });
  });

  group('SOLID DIP: IAuthStorage & InMemoryAuthStorage', () {
    test('in-memory storage performs CRUD operations cleanly without disk I/O', () async {
      final storage = InMemoryAuthStorage();
      expect(await storage.getToken(), isNull);
      expect(await storage.getUserJson(), isNull);

      await storage.saveToken('test_jwt_token');
      expect(await storage.getToken(), 'test_jwt_token');

      await storage.saveUserJson('{"id":1,"name":"Dr. House"}');
      expect(await storage.getUserJson(), '{"id":1,"name":"Dr. House"}');

      await storage.clearAll();
      expect(await storage.getToken(), isNull);
      expect(await storage.getUserJson(), isNull);
    });

    test('ApiService supports dependency injection with custom IAuthStorage', () async {
      final fakeStorage = InMemoryAuthStorage(initialToken: 'secret_injected_token');
      final api = ApiService.withDeps(storage: fakeStorage);

      expect(await api.loadToken(), 'secret_injected_token');
    });
  });

  group('SOLID Modular Widgets', () {
    testWidgets('PrescriptionStatusBadge renders label and colors according to status', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PrescriptionStatusBadge(status: PrescriptionStatus.active),
          ),
        ),
      );

      expect(find.text(PrescriptionStatus.active.label), findsOneWidget);
    });

    testWidgets('PrescriptionVitalsSummary renders formatted vital signs', (tester) async {
      final prescription = Prescription(
        temp: '37.2',
        weight: '70.5',
        height: '175',
        pressure: '120/80',
        saturation: '98',
        ppm: '72',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrescriptionVitalsSummary(prescription: prescription),
          ),
        ),
      );

      expect(find.text('Signos vitales'), findsOneWidget);
      expect(find.text('37.2 °C'), findsOneWidget);
      expect(find.text('70.5 kg'), findsOneWidget);
      expect(find.text('175 cm'), findsOneWidget);
      expect(find.text('120/80'), findsOneWidget);
      expect(find.text('98 %'), findsOneWidget);
      expect(find.text('72'), findsOneWidget);
    });

    testWidgets('PrescriptionPatientCard renders patient full details', (tester) async {
      final patient = Patient(
        firstName: 'Carlos',
        lastName: 'Pérez',
        identification: 'V-12345678',
        email: 'carlos@example.com',
        birthDate: '1995-05-15',
        gender: 'male',
        phone: ['04141234567'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrescriptionPatientCard(patient: patient),
          ),
        ),
      );

      expect(find.text('Información del paciente'), findsOneWidget);
      expect(find.text('Carlos Pérez'), findsOneWidget);
      expect(find.text('V-12345678'), findsOneWidget);
      expect(find.text('carlos@example.com'), findsOneWidget);
    });

    testWidgets('PrescriptionMedicamentsCard renders empty state and list state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PrescriptionMedicamentsCard(medicaments: []),
          ),
        ),
      );

      expect(find.text('No hay medicamentos prescritos.'), findsOneWidget);

      final testMeds = [
        PrescriptionMedicament(
          id: 1,
          activeIngredient: 'Ibuprofeno',
          concentration: '400mg',
          type: 'Comprimido',
          group: 'Analgésico',
          dosage: '1 cada 8 horas',
          frequency: '8h',
          duration: '3 días',
          medicamentQuantity: 10,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrescriptionMedicamentsCard(medicaments: testMeds),
          ),
        ),
      );

      expect(find.text('Ibuprofeno'), findsOneWidget);
      expect(find.text('400mg'), findsOneWidget);
      expect(find.text('1 cada 8 horas'), findsOneWidget);
      expect(find.text('3 días'), findsOneWidget);
    });
  });
}

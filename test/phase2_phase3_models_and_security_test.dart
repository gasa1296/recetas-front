import 'package:flutter_test/flutter_test.dart';
import 'package:front/models/clinical_record.dart';
import 'package:front/models/prescription.dart';
import 'package:front/services/auth_storage.dart';

void main() {
  group('Phase 2 & 3 Models and Signature PIN Security', () {
    test('ClinicalCheckResult parses allergy, interaction and controlled alerts', () {
      final result = ClinicalCheckResult.fromJson({
        'has_alerts': true,
        'has_high_risk': true,
        'requires_special_control': true,
        'alerts': [
          {
            'code': 'ALLERGY_CROSS_REACTIVITY',
            'category': 'allergy',
            'severity': 'high',
            'title': 'Alerta de Alergia: Amoxicilina',
            'message': 'Reactividad cruzada con Penicilina',
            'medicaments': ['Amoxicilina'],
          },
        ],
      });

      expect(result.hasAlerts, isTrue);
      expect(result.hasHighRisk, isTrue);
      expect(result.requiresSpecialControl, isTrue);
      expect(result.alerts.length, 1);
      expect(result.alerts.first.isHigh, isTrue);
    });

    test('PatientClinicalRecord parses longitudinal vitals and BMI', () {
      final record = PatientClinicalRecord.fromJson({
        'patient': {
          'id': 12,
          'first_name': 'Ana',
          'last_name': 'Gómez',
          'identification': 'V-19000111',
        },
        'summary': {
          'prescriptions_count': 3,
          'examinations_count': 1,
          'appointments_count': 2,
          'media_count': 0,
          'latest_bmi': 24.7,
          'bmi_category': 'Normopeso',
          'known_allergies': ['Penicilina'],
        },
        'vitals_timeline': [
          {
            'prescription_id': 99,
            'weight': 80,
            'height': 180,
            'bmi': 24.7,
            'pressure': '120/80',
            'systolic': 120,
            'diastolic': 80,
          },
        ],
        'recent_prescriptions': [],
      });

      expect(record.latestBmi, 24.7);
      expect(record.bmiCategory, 'Normopeso');
      expect(record.knownAllergies, ['Penicilina']);
      expect(record.vitalsTimeline.first.systolic, 120);
      expect(record.vitalsTimeline.first.diastolic, 80);
    });

    test('Prescription parses dispensations ledger and itemized remaining quantities', () {
      final rx = Prescription.fromJson({
        'id': 50,
        'status': 2,
        'is_controlled_prescription': true,
        'medicaments': [
          {
            'id': 4,
            'active_ingredient': 'Alprazolam',
            'concentration': '0.5 mg',
            'type': 'Tabletas',
            'group': 'Ansiolitico',
            'is_controlled_substance': true,
            'dosage': '0.5mg',
            'frequency': '24h',
            'duration': '15d',
            'medicament_quantity': 15,
            'dispensed_quantity': 5,
            'remaining_quantity': 10,
          },
        ],
        'dispensations': [
          {
            'id': 8,
            'mode': 'partial',
            'pharmacy_name': 'Farmacia Norte',
            'dispensed_at': '2026-11-26T00:00:00Z',
            'dispensed_by': {'name': 'Farm. Luisa'},
            'items': [
              {
                'medicament_id': 4,
                'quantity_prescribed': 15,
                'quantity_dispensed': 5,
                'lot_number': 'L-77',
              },
            ],
          },
        ],
      });

      expect(rx.isControlledPrescription, isTrue);
      expect(rx.medicaments!.first.isControlledSubstance, isTrue);
      expect(rx.medicaments!.first.remainingQuantity, 10);
      expect(rx.dispensations.first.pharmacyName, 'Farmacia Norte');
      expect(rx.dispensations.first.items.first.lotNumber, 'L-77');
    });

    test('InMemoryAuthStorage persists and clears signature PIN cleanly', () async {
      final storage = InMemoryAuthStorage();
      expect(await storage.hasSignaturePin(), isFalse);

      await storage.saveSignaturePin('4321');
      expect(await storage.hasSignaturePin(), isTrue);
      expect(await storage.verifySignaturePin('4321'), isTrue);
      expect(await storage.verifySignaturePin('9999'), isFalse);

      await storage.clearSignaturePin();
      expect(await storage.hasSignaturePin(), isFalse);
    });
  });
}

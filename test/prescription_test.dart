import 'package:flutter_test/flutter_test.dart';
import 'package:front/models/prescription.dart';

void main() {
  group('Prescription Model Tests', () {
    test('parses status correctly and exposes status getters', () {
      final draft = Prescription.fromJson({'id': 1, 'status': 0});
      expect(draft.isDraft, isTrue);
      expect(draft.isActive, isFalse);

      final active = Prescription.fromJson({
        'id': 2,
        'status': 1,
        'prescription_hash': 'hash-active-xyz',
        'expires_at': '2026-10-01',
      });
      expect(active.isActive, isTrue);
      expect(active.prescriptionHash, 'hash-active-xyz');
      expect(active.expiresAt, '2026-10-01');

      final nulled = Prescription.fromJson({'id': 3, 'status': 5});
      expect(nulled.isNulled, isTrue);
    });

    test('parses medicament with recommended brand', () {
      final prescription = Prescription.fromJson({
        'id': 1,
        'medicaments': [
          {
            'id': 10,
            'active_ingredient': 'Amoxicilina',
            'concentration': '500mg',
            'type': 'Tableta',
            'group': 'Antibiotico',
            'dosage': '1 tableta',
            'frequency': 'Cada 8 horas',
            'duration': '7 dias',
            'medicament_quantity': 21,
            'recommended_brand': 'Amoxil',
          }
        ]
      });

      expect(prescription.medicaments, isNotNull);
      expect(prescription.medicaments!.length, 1);
      final med = prescription.medicaments!.first;
      expect(med.activeIngredient, 'Amoxicilina');
      expect(med.recommendedBrand, 'Amoxil');
    });

    test('parses createdAt and exposes createdAtDate getter', () {
      final p = Prescription.fromJson({
        'id': 1,
        'created_at': '2026-09-03T10:30:00.000000Z',
      });
      expect(p.createdAt, '2026-09-03T10:30:00.000000Z');
      expect(p.createdAtDate, isNotNull);
      expect(p.createdAtDate!.year, 2026);
      expect(p.createdAtDate!.month, 9);
      expect(p.createdAtDate!.day, 3);
    });
  });
}

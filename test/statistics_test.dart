import 'package:flutter_test/flutter_test.dart';
import 'package:front/models/prescription_statistics.dart';
import 'package:front/models/laboratory.dart';

void main() {
  group('Statistics Models Tests', () {
    test('StatisticsOverview parses json correctly', () {
      final json = {
        'total_prescriptions': 25,
        'active_prescriptions': 18,
        'dispensed_prescriptions': 7,
        'total_patients_attended': 14,
        'total_medicaments_prescribed': 52,
        'total_units_prescribed': 320,
        'average_medicaments_per_prescription': 2.1,
      };

      final ov = StatisticsOverview.fromJson(json);

      expect(ov.totalPrescriptions, 25);
      expect(ov.activePrescriptions, 18);
      expect(ov.dispensedPrescriptions, 7);
      expect(ov.totalPatientsAttended, 14);
      expect(ov.totalMedicamentsPrescribed, 52);
      expect(ov.totalUnitsPrescribed, 320);
      expect(ov.averageMedicamentsPerPrescription, 2.1);
    });

    test('MedicamentStat parses active ingredient and calculations', () {
      final json = {
        'medicament_id': 1,
        'active_ingredient': 'Amoxicilina / Acido Clavulanico',
        'type': 'Comprimido',
        'group': 'Antibiotico',
        'prescription_count': 15,
        'total_quantity': 45,
        'percentage': 28.8,
      };

      final stat = MedicamentStat.fromJson(json);

      expect(stat.medicamentId, 1);
      expect(stat.activeIngredient, 'Amoxicilina / Acido Clavulanico');
      expect(stat.type, 'Comprimido');
      expect(stat.group, 'Antibiotico');
      expect(stat.prescriptionCount, 15);
      expect(stat.totalQuantity, 45);
      expect(stat.percentage, 28.8);
    });

    test('BrandStat and LaboratoryStat parse properly', () {
      final brandJson = {
        'brand_name': 'Atamel Forte',
        'laboratory_name': 'Calox International',
        'prescription_count': 12,
        'percentage': 23.5,
      };

      final brandStat = BrandStat.fromJson(brandJson);
      expect(brandStat.brandName, 'Atamel Forte');
      expect(brandStat.laboratoryName, 'Calox International');
      expect(brandStat.prescriptionCount, 12);
      expect(brandStat.percentage, 23.5);

      final labJson = {
        'laboratory_name': 'Laboratorios Leti',
        'country': 'Venezuela',
        'prescription_count': 20,
        'percentage': 38.5,
      };

      final labStat = LaboratoryStat.fromJson(labJson);
      expect(labStat.laboratoryName, 'Laboratorios Leti');
      expect(labStat.country, 'Venezuela');
      expect(labStat.prescriptionCount, 20);
      expect(labStat.percentage, 38.5);
    });

    test('PatientStat and TimelineStat parse properly', () {
      final patientJson = {
        'patient_id': 5,
        'patient_name': 'Carlos Perez',
        'identification': 'V-18456123',
        'gender': 'M',
        'prescriptions_count': 4,
        'distinct_medicaments': 3,
        'last_prescription_at': '2026-09-01 10:30:00',
      };

      final pStat = PatientStat.fromJson(patientJson);
      expect(pStat.patientId, 5);
      expect(pStat.patientName, 'Carlos Perez');
      expect(pStat.identification, 'V-18456123');
      expect(pStat.prescriptionsCount, 4);
      expect(pStat.distinctMedicaments, 3);

      final timelineJson = {
        'period': '2026-09',
        'total': 18,
      };

      final timeStat = TimelineStat.fromJson(timelineJson);
      expect(timeStat.period, '2026-09');
      expect(timeStat.total, 18);
    });

    test('Laboratory and Brand models parse correctly', () {
      final labJson = {
        'id': 1,
        'name': 'Bayer Healthcare',
        'code': 'J-00142856-9',
        'country': 'Alemania',
        'is_active': true,
        'brands': [
          {'id': 1, 'laboratory_id': 1, 'name': 'Aspirina Protect', 'is_active': true},
          {'id': 2, 'laboratory_id': 1, 'name': 'Baycuten', 'is_active': true},
        ],
      };

      final lab = Laboratory.fromJson(labJson);
      expect(lab.name, 'Bayer Healthcare');
      expect(lab.brands.length, 2);
      expect(lab.brands[0].name, 'Aspirina Protect');
    });
  });
}

import 'appointment.dart';
import 'examination.dart';
import 'patient.dart';
import 'patient_media.dart';
import 'prescription.dart';

class ClinicalAlert {
  final String code;
  final String category;
  final String severity;
  final String title;
  final String message;
  final List<String> medicaments;

  const ClinicalAlert({
    required this.code,
    required this.category,
    required this.severity,
    required this.title,
    required this.message,
    this.medicaments = const [],
  });

  bool get isHigh => severity == 'high';

  factory ClinicalAlert.fromJson(Map<String, dynamic> json) {
    return ClinicalAlert(
      code: (json['code'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      severity: (json['severity'] ?? 'medium').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      medicaments: (json['medicaments'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

class ClinicalCheckResult {
  final bool hasAlerts;
  final bool hasHighRisk;
  final bool requiresSpecialControl;
  final List<ClinicalAlert> alerts;

  const ClinicalCheckResult({
    this.hasAlerts = false,
    this.hasHighRisk = false,
    this.requiresSpecialControl = false,
    this.alerts = const [],
  });

  factory ClinicalCheckResult.fromJson(Map<String, dynamic> json) {
    final rawAlerts = (json['alerts'] as List?) ?? const [];
    return ClinicalCheckResult(
      hasAlerts: json['has_alerts'] == true,
      hasHighRisk: json['has_high_risk'] == true,
      requiresSpecialControl: json['requires_special_control'] == true,
      alerts: rawAlerts
          .whereType<Map<String, dynamic>>()
          .map(ClinicalAlert.fromJson)
          .toList(),
    );
  }
}

class DispensationItemSummary {
  final int medicamentId;
  final int quantityPrescribed;
  final int quantityDispensed;
  final String? lotNumber;
  final String? notes;

  const DispensationItemSummary({
    required this.medicamentId,
    required this.quantityPrescribed,
    required this.quantityDispensed,
    this.lotNumber,
    this.notes,
  });

  factory DispensationItemSummary.fromJson(Map<String, dynamic> json) {
    return DispensationItemSummary(
      medicamentId: int.tryParse((json['medicament_id'] ?? 0).toString()) ?? 0,
      quantityPrescribed:
          int.tryParse((json['quantity_prescribed'] ?? 0).toString()) ?? 0,
      quantityDispensed:
          int.tryParse((json['quantity_dispensed'] ?? 0).toString()) ?? 0,
      lotNumber: json['lot_number']?.toString(),
      notes: json['notes']?.toString(),
    );
  }
}

class PrescriptionDispensationSummary {
  final int id;
  final String mode;
  final String? pharmacyName;
  final String? notes;
  final String? dispensedAt;
  final String? dispensedByName;
  final List<DispensationItemSummary> items;

  const PrescriptionDispensationSummary({
    required this.id,
    required this.mode,
    this.pharmacyName,
    this.notes,
    this.dispensedAt,
    this.dispensedByName,
    this.items = const [],
  });

  factory PrescriptionDispensationSummary.fromJson(Map<String, dynamic> json) {
    final by = json['dispensed_by'];
    final byName = by is Map<String, dynamic> ? by['name']?.toString() : null;
    final rawItems = (json['items'] as List?) ?? const [];

    return PrescriptionDispensationSummary(
      id: int.tryParse((json['id'] ?? 0).toString()) ?? 0,
      mode: (json['mode'] ?? 'full').toString(),
      pharmacyName: json['pharmacy_name']?.toString(),
      notes: json['notes']?.toString(),
      dispensedAt: json['dispensed_at']?.toString(),
      dispensedByName: byName,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(DispensationItemSummary.fromJson)
          .toList(),
    );
  }
}

class VitalSignPoint {
  final int prescriptionId;
  final String? recordedAt;
  final double? temp;
  final double? weight;
  final double? height;
  final double? bmi;
  final String? pressure;
  final int? systolic;
  final int? diastolic;
  final double? saturation;
  final double? ppm;

  const VitalSignPoint({
    required this.prescriptionId,
    this.recordedAt,
    this.temp,
    this.weight,
    this.height,
    this.bmi,
    this.pressure,
    this.systolic,
    this.diastolic,
    this.saturation,
    this.ppm,
  });

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    return double.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  factory VitalSignPoint.fromJson(Map<String, dynamic> json) {
    return VitalSignPoint(
      prescriptionId: _toInt(json['prescription_id']) ?? 0,
      recordedAt: json['recorded_at']?.toString(),
      temp: _toDouble(json['temp']),
      weight: _toDouble(json['weight']),
      height: _toDouble(json['height']),
      bmi: _toDouble(json['bmi']),
      pressure: json['pressure']?.toString(),
      systolic: _toInt(json['systolic']),
      diastolic: _toInt(json['diastolic']),
      saturation: _toDouble(json['saturation']),
      ppm: _toDouble(json['ppm']),
    );
  }
}

class PatientClinicalRecord {
  final Patient patient;
  final int prescriptionsCount;
  final int examinationsCount;
  final int appointmentsCount;
  final int mediaCount;
  final double? latestBmi;
  final String? bmiCategory;
  final List<String> knownAllergies;
  final List<VitalSignPoint> vitalsTimeline;
  final List<Prescription> recentPrescriptions;
  final List<Examination> examinations;
  final List<Appointment> appointments;
  final List<PatientMedia> media;

  const PatientClinicalRecord({
    required this.patient,
    this.prescriptionsCount = 0,
    this.examinationsCount = 0,
    this.appointmentsCount = 0,
    this.mediaCount = 0,
    this.latestBmi,
    this.bmiCategory,
    this.knownAllergies = const [],
    this.vitalsTimeline = const [],
    this.recentPrescriptions = const [],
    this.examinations = const [],
    this.appointments = const [],
    this.media = const [],
  });

  factory PatientClinicalRecord.fromJson(Map<String, dynamic> json) {
    final summary =
        (json['summary'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final rawVitals = (json['vitals_timeline'] as List?) ?? const [];
    final rawPrescriptions =
        (json['recent_prescriptions'] as List?) ?? const [];
    final rawExaminations = (json['examinations'] as List?) ?? const [];
    final rawAppointments = (json['appointments'] as List?) ?? const [];
    final rawMedia = (json['media'] as List?) ?? const [];

    return PatientClinicalRecord(
      patient: Patient.fromJson(
        (json['patient'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      prescriptionsCount:
          int.tryParse((summary['prescriptions_count'] ?? 0).toString()) ?? 0,
      examinationsCount:
          int.tryParse((summary['examinations_count'] ?? 0).toString()) ?? 0,
      appointmentsCount:
          int.tryParse((summary['appointments_count'] ?? 0).toString()) ?? 0,
      mediaCount: int.tryParse((summary['media_count'] ?? 0).toString()) ?? 0,
      latestBmi: VitalSignPoint._toDouble(summary['latest_bmi']),
      bmiCategory: summary['bmi_category']?.toString(),
      knownAllergies: (summary['known_allergies'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      vitalsTimeline: rawVitals
          .whereType<Map<String, dynamic>>()
          .map(VitalSignPoint.fromJson)
          .toList(),
      recentPrescriptions: rawPrescriptions
          .whereType<Map<String, dynamic>>()
          .map(Prescription.fromJson)
          .toList(),
      examinations: rawExaminations
          .whereType<Map<String, dynamic>>()
          .map(Examination.fromJson)
          .toList(),
      appointments: rawAppointments
          .whereType<Map<String, dynamic>>()
          .map(Appointment.fromJson)
          .toList(),
      media: rawMedia
          .whereType<Map<String, dynamic>>()
          .map(PatientMedia.fromJson)
          .toList(),
    );
  }
}

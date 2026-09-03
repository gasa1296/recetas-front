class StatisticsOverview {
  final int totalPrescriptions;
  final int activePrescriptions;
  final int dispensedPrescriptions;
  final int totalPatientsAttended;
  final int totalMedicamentsPrescribed;
  final int totalUnitsPrescribed;
  final double averageMedicamentsPerPrescription;

  const StatisticsOverview({
    required this.totalPrescriptions,
    required this.activePrescriptions,
    required this.dispensedPrescriptions,
    required this.totalPatientsAttended,
    required this.totalMedicamentsPrescribed,
    required this.totalUnitsPrescribed,
    required this.averageMedicamentsPerPrescription,
  });

  factory StatisticsOverview.fromJson(Map<String, dynamic> json) {
    return StatisticsOverview(
      totalPrescriptions: (json['total_prescriptions'] as num?)?.toInt() ?? 0,
      activePrescriptions: (json['active_prescriptions'] as num?)?.toInt() ?? 0,
      dispensedPrescriptions: (json['dispensed_prescriptions'] as num?)?.toInt() ?? 0,
      totalPatientsAttended: (json['total_patients_attended'] as num?)?.toInt() ?? 0,
      totalMedicamentsPrescribed: (json['total_medicaments_prescribed'] as num?)?.toInt() ?? 0,
      totalUnitsPrescribed: (json['total_units_prescribed'] as num?)?.toInt() ?? 0,
      averageMedicamentsPerPrescription: (json['average_medicaments_per_prescription'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static const empty = StatisticsOverview(
    totalPrescriptions: 0,
    activePrescriptions: 0,
    dispensedPrescriptions: 0,
    totalPatientsAttended: 0,
    totalMedicamentsPrescribed: 0,
    totalUnitsPrescribed: 0,
    averageMedicamentsPerPrescription: 0.0,
  );
}

class MedicamentStat {
  final int medicamentId;
  final String activeIngredient;
  final String? type;
  final String? group;
  final int prescriptionCount;
  final int totalQuantity;
  final double percentage;

  const MedicamentStat({
    required this.medicamentId,
    required this.activeIngredient,
    this.type,
    this.group,
    required this.prescriptionCount,
    required this.totalQuantity,
    required this.percentage,
  });

  factory MedicamentStat.fromJson(Map<String, dynamic> json) {
    return MedicamentStat(
      medicamentId: (json['medicament_id'] as num?)?.toInt() ?? 0,
      activeIngredient: json['active_ingredient'] as String? ?? '',
      type: json['type'] as String?,
      group: json['group'] as String?,
      prescriptionCount: (json['prescription_count'] as num?)?.toInt() ?? 0,
      totalQuantity: (json['total_quantity'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class BrandStat {
  final String brandName;
  final String? laboratoryName;
  final int prescriptionCount;
  final double percentage;

  const BrandStat({
    required this.brandName,
    this.laboratoryName,
    required this.prescriptionCount,
    required this.percentage,
  });

  factory BrandStat.fromJson(Map<String, dynamic> json) {
    return BrandStat(
      brandName: json['brand_name'] as String? ?? 'Sin Marca',
      laboratoryName: json['laboratory_name'] as String?,
      prescriptionCount: (json['prescription_count'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class LaboratoryStat {
  final String laboratoryName;
  final String? country;
  final int prescriptionCount;
  final double percentage;

  const LaboratoryStat({
    required this.laboratoryName,
    this.country,
    required this.prescriptionCount,
    required this.percentage,
  });

  factory LaboratoryStat.fromJson(Map<String, dynamic> json) {
    return LaboratoryStat(
      laboratoryName: json['laboratory_name'] as String? ?? 'Genérico / No especificado',
      country: json['country'] as String?,
      prescriptionCount: (json['prescription_count'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PatientStat {
  final int patientId;
  final String patientName;
  final String? identification;
  final String? gender;
  final int prescriptionsCount;
  final int distinctMedicaments;
  final String? lastPrescriptionAt;

  const PatientStat({
    required this.patientId,
    required this.patientName,
    this.identification,
    this.gender,
    required this.prescriptionsCount,
    required this.distinctMedicaments,
    this.lastPrescriptionAt,
  });

  factory PatientStat.fromJson(Map<String, dynamic> json) {
    return PatientStat(
      patientId: (json['patient_id'] as num?)?.toInt() ?? 0,
      patientName: json['patient_name'] as String? ?? '',
      identification: json['identification'] as String?,
      gender: json['gender'] as String?,
      prescriptionsCount: (json['prescriptions_count'] as num?)?.toInt() ?? 0,
      distinctMedicaments: (json['distinct_medicaments'] as num?)?.toInt() ?? 0,
      lastPrescriptionAt: json['last_prescription_at'] as String?,
    );
  }
}

class TimelineStat {
  final String period;
  final int total;

  const TimelineStat({
    required this.period,
    required this.total,
  });

  factory TimelineStat.fromJson(Map<String, dynamic> json) {
    return TimelineStat(
      period: json['period'] as String? ?? '',
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}

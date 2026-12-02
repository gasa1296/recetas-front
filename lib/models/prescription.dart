import 'clinical_record.dart';
import 'patient.dart';
import 'room.dart';
import 'specialty.dart';
import 'user.dart';
import 'medicament.dart';

import 'prescription_status.dart';

class Prescription {
  final int? id;
  final String? temp;
  final String? weight;
  final String? height;
  final String? pressure;
  final String? saturation;
  final String? ppm;
  final String? allergy;
  final String? diagnostic;
  final String? diet;
  final String? comments;
  final int? status;
  final String? prettyStatus;
  final String? prescriptionHash;
  final String? expiresAt;
  final String? createdAt;
  final int? patientId;
  final int? specialtyId;
  final int? roomId;
  final Room? room;
  final Patient? patient;
  final Specialty? specialty;
  final User? user;
  final List<PrescriptionMedicament>? medicaments;
  final bool isControlledPrescription;
  final List<ClinicalAlert> clinicalAlerts;
  final List<PrescriptionDispensationSummary> dispensations;

  Prescription({
    this.id,
    this.temp,
    this.weight,
    this.height,
    this.pressure,
    this.saturation,
    this.ppm,
    this.allergy,
    this.diagnostic,
    this.diet,
    this.comments,
    this.status,
    this.prettyStatus,
    this.prescriptionHash,
    this.expiresAt,
    this.createdAt,
    this.patientId,
    this.specialtyId,
    this.roomId,
    this.room,
    this.patient,
    this.specialty,
    this.user,
    this.medicaments,
    this.isControlledPrescription = false,
    this.clinicalAlerts = const [],
    this.dispensations = const [],
  });

  PrescriptionStatus get statusEnum => PrescriptionStatus.fromCode(status);

  bool get isDraft => statusEnum.isDraft;
  bool get isActive => statusEnum.isActive;
  bool get isPartiallyDispensed => statusEnum.isPartiallyDispensed;
  bool get isFullyDispensed => statusEnum.isFullyDispensed;
  bool get isExpired => statusEnum.isExpired;
  bool get isNulled => statusEnum.isNulled;

  DateTime? get createdAtDate {
    if (createdAt == null || createdAt!.isEmpty) return null;
    return DateTime.tryParse(createdAt!);
  }

  factory Prescription.fromJson(Map<String, dynamic> json) {
    int? parsedStatus;
    if (json['status'] != null) {
      parsedStatus = json['status'] is int
          ? json['status'] as int
          : int.tryParse(json['status'].toString());
    }

    return Prescription(
      id: json['id'],
      temp: json['temp']?.toString(),
      weight: json['weight']?.toString(),
      height: json['height']?.toString(),
      pressure: json['pressure']?.toString(),
      saturation: json['saturation']?.toString(),
      ppm: json['ppm']?.toString(),
      allergy: json['allergy'],
      diagnostic: json['diagnostic'],
      diet: json['diet'],
      comments: json['comments'],
      status: parsedStatus,
      prettyStatus: json['pretty_status'],
      prescriptionHash: json['prescription_hash'],
      expiresAt: json['expires_at'],
      createdAt: json['created_at'],
      patientId: json['patient_id'],
      specialtyId: json['specialty_id'],
      roomId: json['room_id'],
      room: json['room'] != null ? Room.fromJson(json['room']) : null,
      patient: json['patient'] != null ? Patient.fromJson(json['patient']) : null,
      specialty: json['specialty'] != null ? Specialty.fromJson(json['specialty']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      medicaments: json['medicaments'] != null
          ? (json['medicaments'] as List)
              .map((m) => PrescriptionMedicament.fromJson(m))
              .toList()
          : null,
      isControlledPrescription: json['is_controlled_prescription'] == true,
      clinicalAlerts: (json['clinical_alerts'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(ClinicalAlert.fromJson)
              .toList() ??
          const [],
      dispensations: (json['dispensations'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(PrescriptionDispensationSummary.fromJson)
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'temp': temp,
      'weight': weight,
      'height': height,
      'pressure': pressure,
      'saturation': saturation,
      'ppm': ppm,
      'allergy': allergy,
      'diagnostic': diagnostic,
      'diet': diet,
      'comments': comments,
      'patient_id': patientId,
      'specialty_id': specialtyId,
      'room_id': roomId,
      if (createdAt != null) 'created_at': createdAt,
      if (medicaments != null)
        'medicaments': medicaments!.map((m) => m.toJson()).toList(),
    };
  }

  Prescription copyWith({
    int? id,
    String? temp,
    String? weight,
    String? height,
    String? pressure,
    String? saturation,
    String? ppm,
    String? allergy,
    String? diagnostic,
    String? diet,
    String? comments,
    int? status,
    String? prettyStatus,
    String? prescriptionHash,
    String? expiresAt,
    String? createdAt,
    int? patientId,
    int? specialtyId,
    int? roomId,
    Room? room,
    Patient? patient,
    Specialty? specialty,
    User? user,
    List<PrescriptionMedicament>? medicaments,
    bool? isControlledPrescription,
    List<ClinicalAlert>? clinicalAlerts,
    List<PrescriptionDispensationSummary>? dispensations,
  }) {
    return Prescription(
      id: id ?? this.id,
      temp: temp ?? this.temp,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      pressure: pressure ?? this.pressure,
      saturation: saturation ?? this.saturation,
      ppm: ppm ?? this.ppm,
      allergy: allergy ?? this.allergy,
      diagnostic: diagnostic ?? this.diagnostic,
      diet: diet ?? this.diet,
      comments: comments ?? this.comments,
      status: status ?? this.status,
      prettyStatus: prettyStatus ?? this.prettyStatus,
      prescriptionHash: prescriptionHash ?? this.prescriptionHash,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
      patientId: patientId ?? this.patientId,
      specialtyId: specialtyId ?? this.specialtyId,
      roomId: roomId ?? this.roomId,
      room: room ?? this.room,
      patient: patient ?? this.patient,
      specialty: specialty ?? this.specialty,
      user: user ?? this.user,
      medicaments: medicaments ?? this.medicaments,
      isControlledPrescription:
          isControlledPrescription ?? this.isControlledPrescription,
      clinicalAlerts: clinicalAlerts ?? this.clinicalAlerts,
      dispensations: dispensations ?? this.dispensations,
    );
  }
}

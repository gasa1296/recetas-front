import 'patient_media.dart';

class Examination {
  final int id;
  final int patientId;
  final int? userId;
  final int? prescriptionId;
  final String name;
  final String type;
  final DateTime? examinedAt;
  final String? laboratoryName;
  final String? findings;
  final String status;
  final int filesCount;
  final List<PatientMedia> files;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Examination({
    required this.id,
    required this.patientId,
    this.userId,
    this.prescriptionId,
    required this.name,
    this.type = 'laboratory',
    this.examinedAt,
    this.laboratoryName,
    this.findings,
    this.status = 'completed',
    this.filesCount = 0,
    this.files = const [],
    this.createdAt,
    this.updatedAt,
  });

  bool get isLaboratory => type == 'laboratory';
  bool get isImaging => type == 'imaging';
  bool get isPathology => type == 'pathology';
  bool get isCardiology => type == 'cardiology';

  String get prettyType {
    switch (type) {
      case 'laboratory':
        return 'Laboratorio Clínico';
      case 'imaging':
        return 'Imagenología / Ecografía';
      case 'pathology':
        return 'Anatomía Patológica';
      case 'cardiology':
        return 'Cardiología';
      default:
        return 'Otro Estudio';
    }
  }

  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';
  bool get isReviewed => status == 'reviewed';

  String get prettyStatus {
    switch (status) {
      case 'pending':
        return 'Pendiente';
      case 'completed':
        return 'Completado';
      case 'reviewed':
        return 'Revisado';
      default:
        return status;
    }
  }

  factory Examination.fromJson(Map<String, dynamic> json) {
    var rawFiles = json['files'];
    List<PatientMedia> parsedFiles = [];
    if (rawFiles is List) {
      parsedFiles = rawFiles.map((f) => PatientMedia.fromJson(f as Map<String, dynamic>)).toList();
    }

    return Examination(
      id: json['id'],
      patientId: json['patient_id'] ?? 0,
      userId: json['user_id'],
      prescriptionId: json['prescription_id'],
      name: json['name'] ?? '',
      type: json['type'] ?? 'laboratory',
      examinedAt: json['examined_at'] != null ? DateTime.tryParse(json['examined_at'].toString()) : null,
      laboratoryName: json['laboratory_name'],
      findings: json['findings'],
      status: json['status'] ?? 'completed',
      filesCount: json['files_count'] ?? parsedFiles.length,
      files: parsedFiles,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patient_id': patientId,
      if (userId != null) 'user_id': userId,
      if (prescriptionId != null) 'prescription_id': prescriptionId,
      'name': name,
      'type': type,
      if (examinedAt != null) 'examined_at': examinedAt!.toIso8601String().split('T').first,
      if (laboratoryName != null) 'laboratory_name': laboratoryName,
      if (findings != null) 'findings': findings,
      'status': status,
    };
  }
}

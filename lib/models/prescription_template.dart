import 'medicament.dart';
import 'room.dart';
import 'specialty.dart';

class PrescriptionTemplate {
  final int? id;
  final String? name;
  final List<PrescriptionMedicament>? medicaments;
  final String? createdAt;

  PrescriptionTemplate({
    this.id,
    this.name,
    this.medicaments,
    this.createdAt,
  });

  factory PrescriptionTemplate.fromJson(Map<String, dynamic> json) {
    return PrescriptionTemplate(
      id: json['id'],
      name: json['name'],
      medicaments: json['medicaments'] != null
          ? (json['medicaments'] as List)
              .map((m) => PrescriptionMedicament.fromJson(m))
              .toList()
          : null,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      if (medicaments != null)
        'medicaments': medicaments!.map((m) => m.toJson()).toList(),
    };
  }

  PrescriptionTemplate copyWith({
    int? id,
    String? name,
    int? roomId,
    int? specialtyId,
    Room? room,
    Specialty? specialty,
    List<PrescriptionMedicament>? medicaments,
    String? createdAt,
  }) {
    return PrescriptionTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      medicaments: medicaments ?? this.medicaments,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

import 'medicament.dart';
import 'room.dart';
import 'specialty.dart';

class PrescriptionTemplate {
  final int? id;
  final String? name;
  final int? roomId;
  final int? specialtyId;
  final Room? room;
  final Specialty? specialty;
  final List<PrescriptionMedicament>? medicaments;
  final String? createdAt;

  PrescriptionTemplate({
    this.id,
    this.name,
    this.roomId,
    this.specialtyId,
    this.room,
    this.specialty,
    this.medicaments,
    this.createdAt,
  });

  factory PrescriptionTemplate.fromJson(Map<String, dynamic> json) {
    return PrescriptionTemplate(
      id: json['id'],
      name: json['name'],
      roomId: json['room_id'],
      specialtyId: json['specialty_id'],
      room: json['room'] != null ? Room.fromJson(json['room']) : null,
      specialty: json['specialty'] != null ? Specialty.fromJson(json['specialty']) : null,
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
      'room_id': roomId,
      'specialty_id': specialtyId,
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
      roomId: roomId ?? this.roomId,
      specialtyId: specialtyId ?? this.specialtyId,
      room: room ?? this.room,
      specialty: specialty ?? this.specialty,
      medicaments: medicaments ?? this.medicaments,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

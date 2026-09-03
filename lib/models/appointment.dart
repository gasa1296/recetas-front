import 'patient.dart';
import 'room.dart';
import 'specialty.dart';
import 'user.dart';

class Appointment {
  final int? id;
  final int? userId;
  final int? patientId;
  final int? roomId;
  final int? specialtyId;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? reason;
  final String status;
  final String? notes;
  final String reminderChannel;
  final bool reminderEnabled;
  final DateTime? reminderSentAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;
  final Patient? patient;
  final Room? room;
  final Specialty? specialty;

  Appointment({
    this.id,
    this.userId,
    this.patientId,
    this.roomId,
    this.specialtyId,
    this.startsAt,
    this.endsAt,
    this.reason,
    this.status = 'scheduled',
    this.notes,
    this.reminderChannel = 'email',
    this.reminderEnabled = true,
    this.reminderSentAt,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.patient,
    this.room,
    this.specialty,
  });

  bool get isScheduled => status == 'scheduled';
  bool get isConfirmed => status == 'confirmed';
  bool get isInWaitingRoom => status == 'in_waiting_room';
  bool get isInConsultation => status == 'in_consultation';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get isNoShow => status == 'no_show';

  int get durationMinutes {
    if (startsAt != null && endsAt != null) {
      final diff = endsAt!.difference(startsAt!).inMinutes;
      return diff > 0 ? diff : 30;
    }
    return 30;
  }

  String get prettyStatus {
    switch (status) {
      case 'scheduled':
        return 'Programada';
      case 'confirmed':
        return 'Confirmada';
      case 'in_waiting_room':
        return 'En sala de espera';
      case 'in_consultation':
        return 'En consulta';
      case 'completed':
        return 'Completada';
      case 'cancelled':
        return 'Cancelada';
      case 'no_show':
        return 'No asistió';
      default:
        return status;
    }
  }

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      userId: json['user_id'],
      patientId: json['patient_id'],
      roomId: json['room_id'],
      specialtyId: json['specialty_id'],
      startsAt: json['starts_at'] != null ? DateTime.tryParse(json['starts_at'].toString()) : null,
      endsAt: json['ends_at'] != null ? DateTime.tryParse(json['ends_at'].toString()) : null,
      reason: json['reason'],
      status: json['status'] ?? 'scheduled',
      notes: json['notes'],
      reminderChannel: json['reminder_channel'] ?? 'email',
      reminderEnabled: json['reminder_enabled'] == true || json['reminder_enabled'] == 1,
      reminderSentAt: json['reminder_sent_at'] != null ? DateTime.tryParse(json['reminder_sent_at'].toString()) : null,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      patient: json['patient'] != null ? Patient.fromJson(json['patient']) : null,
      room: json['room'] != null ? Room.fromJson(json['room']) : null,
      specialty: json['specialty'] != null ? Specialty.fromJson(json['specialty']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (patientId != null) 'patient_id': patientId,
      if (roomId != null) 'room_id': roomId,
      if (specialtyId != null) 'specialty_id': specialtyId,
      if (startsAt != null) 'starts_at': startsAt!.toIso8601String(),
      if (endsAt != null) 'ends_at': endsAt!.toIso8601String(),
      if (reason != null) 'reason': reason,
      'status': status,
      if (notes != null) 'notes': notes,
      'reminder_channel': reminderChannel,
      'reminder_enabled': reminderEnabled,
    };
  }

  Appointment copyWith({
    int? id,
    int? userId,
    int? patientId,
    int? roomId,
    int? specialtyId,
    DateTime? startsAt,
    DateTime? endsAt,
    String? reason,
    String? status,
    String? notes,
    String? reminderChannel,
    bool? reminderEnabled,
    DateTime? reminderSentAt,
    User? user,
    Patient? patient,
    Room? room,
    Specialty? specialty,
  }) {
    return Appointment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      patientId: patientId ?? this.patientId,
      roomId: roomId ?? this.roomId,
      specialtyId: specialtyId ?? this.specialtyId,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      reminderChannel: reminderChannel ?? this.reminderChannel,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderSentAt: reminderSentAt ?? this.reminderSentAt,
      user: user ?? this.user,
      patient: patient ?? this.patient,
      room: room ?? this.room,
      specialty: specialty ?? this.specialty,
    );
  }
}

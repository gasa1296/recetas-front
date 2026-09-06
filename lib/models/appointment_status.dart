import 'package:flutter/material.dart';

enum AppointmentStatus {
  scheduled(
    value: 'scheduled',
    label: 'Programada',
    color: Color(0xFF6366F1),
    backgroundColor: Color(0xFFEEF2FF),
    icon: Icons.event_outlined,
  ),
  confirmed(
    value: 'confirmed',
    label: 'Confirmada',
    color: Color(0xFF0284C7),
    backgroundColor: Color(0xFFE0F2FE),
    icon: Icons.check_circle_outline_rounded,
  ),
  inWaitingRoom(
    value: 'in_waiting_room',
    label: 'En sala de espera',
    color: Color(0xFFD97706),
    backgroundColor: Color(0xFFFEF3C7),
    icon: Icons.airline_seat_recline_normal_rounded,
  ),
  inConsultation(
    value: 'in_consultation',
    label: 'En consulta',
    color: Color(0xFF8B5CF6),
    backgroundColor: Color(0xFFF3E8FF),
    icon: Icons.meeting_room_outlined,
  ),
  completed(
    value: 'completed',
    label: 'Completada',
    color: Color(0xFF059669),
    backgroundColor: Color(0xFFD1FAE5),
    icon: Icons.done_all_rounded,
  ),
  cancelled(
    value: 'cancelled',
    label: 'Cancelada',
    color: Color(0xFFDC2626),
    backgroundColor: Color(0xFFFEE2E2),
    icon: Icons.cancel_outlined,
  ),
  noShow(
    value: 'no_show',
    label: 'No asistió',
    color: Color(0xFF6B7280),
    backgroundColor: Color(0xFFE5E7EB),
    icon: Icons.person_off_outlined,
  );

  final String value;
  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData icon;

  const AppointmentStatus({
    required this.value,
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.icon,
  });

  static AppointmentStatus fromValue(String? value) {
    return AppointmentStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => AppointmentStatus.scheduled,
    );
  }

  bool get isScheduled => this == AppointmentStatus.scheduled;
  bool get isConfirmed => this == AppointmentStatus.confirmed;
  bool get isInWaitingRoom => this == AppointmentStatus.inWaitingRoom;
  bool get isInConsultation => this == AppointmentStatus.inConsultation;
  bool get isCompleted => this == AppointmentStatus.completed;
  bool get isCancelled => this == AppointmentStatus.cancelled;
  bool get isNoShow => this == AppointmentStatus.noShow;
}

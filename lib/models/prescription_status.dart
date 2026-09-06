import 'package:flutter/material.dart';

enum PrescriptionStatus {
  draft(
    code: 0,
    label: 'Borrador',
    color: Color(0xFF64748B),
    backgroundColor: Color(0xFFF1F5F9),
    icon: Icons.edit_note_rounded,
  ),
  active(
    code: 1,
    label: 'Activa',
    color: Color(0xFF0284C7),
    backgroundColor: Color(0xFFE0F2FE),
    icon: Icons.check_circle_outline_rounded,
  ),
  partiallyDispensed(
    code: 2,
    label: 'Parcialmente dispensada',
    color: Color(0xFFD97706),
    backgroundColor: Color(0xFFFEF3C7),
    icon: Icons.hourglass_top_rounded,
  ),
  fullyDispensed(
    code: 3,
    label: 'Dispensada',
    color: Color(0xFF059669),
    backgroundColor: Color(0xFFD1FAE5),
    icon: Icons.done_all_rounded,
  ),
  expired(
    code: 4,
    label: 'Vencida',
    color: Color(0xFFDC2626),
    backgroundColor: Color(0xFFFEE2E2),
    icon: Icons.timer_off_outlined,
  ),
  nulled(
    code: 5,
    label: 'Anulada',
    color: Color(0xFF4B5563),
    backgroundColor: Color(0xFFE5E7EB),
    icon: Icons.block_rounded,
  );

  final int code;
  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData icon;

  const PrescriptionStatus({
    required this.code,
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.icon,
  });

  static PrescriptionStatus fromCode(int? code) {
    return PrescriptionStatus.values.firstWhere(
      (s) => s.code == code,
      orElse: () => PrescriptionStatus.draft,
    );
  }

  bool get isDraft => this == PrescriptionStatus.draft;
  bool get isActive => this == PrescriptionStatus.active;
  bool get isPartiallyDispensed => this == PrescriptionStatus.partiallyDispensed;
  bool get isFullyDispensed => this == PrescriptionStatus.fullyDispensed;
  bool get isExpired => this == PrescriptionStatus.expired;
  bool get isNulled => this == PrescriptionStatus.nulled;

  bool get canBeEdited => isDraft;
  bool get canBeFinished => isDraft;
  bool get canBeNulled => isActive || isDraft;
  bool get canBePrinted => !isDraft && !isNulled;
}

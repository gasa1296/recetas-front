import 'package:flutter/material.dart';

enum ExaminationStatus {
  completed(
    value: 'completed',
    label: 'Completado',
    color: Color(0xFF059669),
    backgroundColor: Color(0xFFD1FAE5),
    icon: Icons.check_circle_outline_rounded,
  ),
  pending(
    value: 'pending',
    label: 'Pendiente',
    color: Color(0xFFD97706),
    backgroundColor: Color(0xFFFEF3C7),
    icon: Icons.hourglass_empty_rounded,
  ),
  reviewed(
    value: 'reviewed',
    label: 'Revisado',
    color: Color(0xFF0284C7),
    backgroundColor: Color(0xFFE0F2FE),
    icon: Icons.verified_outlined,
  );

  final String value;
  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData icon;

  const ExaminationStatus({
    required this.value,
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.icon,
  });

  static ExaminationStatus fromValue(String? value) {
    return ExaminationStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => ExaminationStatus.pending,
    );
  }

  bool get isCompleted => this == ExaminationStatus.completed;
  bool get isPending => this == ExaminationStatus.pending;
  bool get isReviewed => this == ExaminationStatus.reviewed;
}

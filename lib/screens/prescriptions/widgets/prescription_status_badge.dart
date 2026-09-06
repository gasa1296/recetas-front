import 'package:flutter/material.dart';
import '../../../models/prescription.dart';
import '../../../models/prescription_status.dart';

class PrescriptionStatusBadge extends StatelessWidget {
  final PrescriptionStatus status;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  const PrescriptionStatusBadge({
    super.key,
    required this.status,
    this.fontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  factory PrescriptionStatusBadge.fromPrescription(
    Prescription prescription, {
    double fontSize = 12,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  }) {
    return PrescriptionStatusBadge(
      status: prescription.statusEnum,
      fontSize: fontSize,
      padding: padding,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: fontSize + 2, color: status.color),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}

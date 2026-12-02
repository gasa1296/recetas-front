import 'package:flutter/material.dart';
import '../../../models/clinical_record.dart';

class ClinicalAlertsBanner extends StatelessWidget {
  final List<ClinicalAlert> alerts;

  const ClinicalAlertsBanner({
    super.key,
    required this.alerts,
  });

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: alerts.map((alert) {
        final isHigh = alert.isHigh;
        final bgColor =
            isHigh ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB);
        final borderColor =
            isHigh ? const Color(0xFFFCA5A5) : const Color(0xFFFCD34D);
        final textColor =
            isHigh ? const Color(0xFF991B1B) : const Color(0xFF92400E);
        final icon = isHigh
            ? Icons.warning_amber_rounded
            : Icons.info_outline_rounded;

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: textColor, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      alert.message,
                      style: TextStyle(fontSize: 12.5, color: textColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

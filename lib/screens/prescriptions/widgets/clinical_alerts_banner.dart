import 'package:flutter/material.dart';
import '../../../config/theme.dart';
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

    final palette = context.palette;

    return Column(
      children: alerts.map((alert) {
        final isHigh = alert.isHigh;
        final bgColor = isHigh ? palette.errorBg : palette.warningBg;
        final textColor = isHigh ? palette.error : palette.warning;
        final borderColor = textColor.withValues(alpha: 0.45);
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

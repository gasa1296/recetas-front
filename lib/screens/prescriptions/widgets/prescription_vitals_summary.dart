import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/prescription.dart';

class PrescriptionVitalsSummary extends StatelessWidget {
  final Prescription prescription;

  const PrescriptionVitalsSummary({
    super.key,
    required this.prescription,
  });

  @override
  Widget build(BuildContext context) {
    final signs = [
      ('Temp', prescription.temp, ' °C', Icons.thermostat_outlined),
      ('Peso', prescription.weight, ' kg', Icons.monitor_weight_outlined),
      ('Altura', prescription.height, ' cm', Icons.height_outlined),
      ('Presión arterial', prescription.pressure, '', Icons.favorite_border_outlined),
      ('Saturación', prescription.saturation, ' %', Icons.air_outlined),
      ('Pulso (PPM)', prescription.ppm, '', Icons.speed_outlined),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Signos vitales',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.brandPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: signs.map((s) {
              final hasValue = s.$2 != null && s.$2!.trim().isNotEmpty;
              return Container(
                width: 140,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.brandBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(s.$4, size: 14, color: AppTheme.brandSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            s.$1,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.brandPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasValue ? '${s.$2}${s.$3}' : '-',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.brandPrimaryLight,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

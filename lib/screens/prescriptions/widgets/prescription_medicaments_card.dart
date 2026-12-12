import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/medicament.dart';

class PrescriptionMedicamentsCard extends StatelessWidget {
  final List<PrescriptionMedicament>? medicaments;

  const PrescriptionMedicamentsCard({
    super.key,
    required this.medicaments,
  });

  Widget _miniInfo(CreaMedPalette palette, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: palette.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value.isNotEmpty ? value : '-',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final list = medicaments ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: palette.successBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.medication_outlined, color: palette.success, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Órdenes de medicamentos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${list.length} ${list.length == 1 ? 'fármaco' : 'fármacos'}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            Text(
              'No hay medicamentos prescritos.',
              style: TextStyle(color: palette.textSecondary),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (_, _) => Divider(height: 24, color: palette.border),
              itemBuilder: (context, index) {
                final med = list[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                med.activeIngredient,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: palette.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${med.type} · ${med.group}',
                                style: TextStyle(fontSize: 12, color: palette.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (med.recommendedBrand != null && med.recommendedBrand!.trim().isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: palette.accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: palette.accent.withValues(alpha: 0.35)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star_rounded, size: 12, color: palette.accent),
                                const SizedBox(width: 3),
                                Text(
                                  med.recommendedBrand!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: palette.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        if (med.concentration.isNotEmpty)
                          _miniInfo(palette, 'Concentración', med.concentration),
                        _miniInfo(palette, 'Dosificación', med.dosage),
                        _miniInfo(palette, 'Frecuencia', med.frequency),
                        _miniInfo(palette, 'Duración', med.duration),
                        if (med.medicamentQuantity != null)
                          _miniInfo(palette, 'Cantidad', med.medicamentQuantity.toString()),
                      ],
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

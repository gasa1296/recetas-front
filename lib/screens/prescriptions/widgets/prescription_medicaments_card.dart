import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/medicament.dart';

class PrescriptionMedicamentsCard extends StatelessWidget {
  final List<PrescriptionMedicament>? medicaments;

  const PrescriptionMedicamentsCard({
    super.key,
    required this.medicaments,
  });

  Widget _miniInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.brandSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value.isNotEmpty ? value : '-',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.brandPrimary,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = medicaments ?? [];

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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.medication_outlined, color: Color(0xFF16A34A), size: 20),
              ),
              const SizedBox(width: 10),
              const Text(
                'Órdenes de medicamentos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.brandPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.brandBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${list.length} ${list.length == 1 ? 'fármaco' : 'fármacos'}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.brandSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            const Text(
              'No hay medicamentos prescritos.',
              style: TextStyle(color: AppTheme.brandSecondary),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(height: 24, color: Color(0xFFF1F5F9)),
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
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.brandPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${med.type} · ${med.group}',
                                style: const TextStyle(fontSize: 12, color: AppTheme.brandSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (med.recommendedBrand != null && med.recommendedBrand!.trim().isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F3FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFDDD6FE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded, size: 12, color: Color(0xFF7C3AED)),
                                const SizedBox(width: 3),
                                Text(
                                  med.recommendedBrand!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF6D28D9),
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
                          _miniInfo('Concentración', med.concentration),
                        _miniInfo('Dosificación', med.dosage),
                        _miniInfo('Frecuencia', med.frequency),
                        _miniInfo('Duración', med.duration),
                        if (med.medicamentQuantity != null)
                          _miniInfo('Cantidad', med.medicamentQuantity.toString()),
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

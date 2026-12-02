import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/clinical_record.dart';
import '../../../models/medicament.dart';

class PrescriptionDispensationsCard extends StatelessWidget {
  final List<PrescriptionMedicament>? medicaments;
  final List<PrescriptionDispensationSummary> dispensations;

  const PrescriptionDispensationsCard({
    super.key,
    required this.medicaments,
    required this.dispensations,
  });

  @override
  Widget build(BuildContext context) {
    final medsWithBalance = (medicaments ?? [])
        .where((m) => (m.medicamentQuantity ?? 0) > 0 || m.dispensedQuantity > 0)
        .toList();

    if (dispensations.isEmpty && medsWithBalance.every((m) => m.dispensedQuantity == 0)) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF059669),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Libro Mayor de Dispensación Farmacéutica',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.brandPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (medsWithBalance.isNotEmpty) ...[
            ...medsWithBalance.map((med) {
              final prescribed = med.medicamentQuantity ?? 0;
              final dispensed = med.dispensedQuantity;
              final remaining = med.remainingQuantity ??
                  (prescribed - dispensed).clamp(0, prescribed);
              final ratio =
                  prescribed > 0 ? (dispensed / prescribed).clamp(0.0, 1.0) : 0.0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            med.activeIngredient,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.brandPrimary,
                            ),
                          ),
                        ),
                        Text(
                          'Entregado: $dispensed / $prescribed · Saldo: $remaining',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.brandTextSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        remaining == 0
                            ? const Color(0xFF059669)
                            : const Color(0xFF0284C7),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (dispensations.isNotEmpty) ...[
            const Divider(height: 24),
            ...dispensations.map((disp) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.brandBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${disp.pharmacyName ?? 'Farmacia Autorizada'} (${disp.mode == 'full' ? 'Total' : 'Parcial'})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppTheme.brandPrimary,
                          ),
                        ),
                        if (disp.dispensedAt != null)
                          Text(
                            disp.dispensedAt!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.brandTextSecondary,
                            ),
                          ),
                      ],
                    ),
                    if (disp.dispensedByName != null)
                      Text(
                        'Farmacéutico: ${disp.dispensedByName}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.brandTextSecondary,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

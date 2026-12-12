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
    final palette = context.palette;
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
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: palette.success,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Libro Mayor de Dispensación Farmacéutica',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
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
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        Text(
                          med.activeIngredient,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          'Entregado: $dispensed / $prescribed · Saldo: $remaining',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor: palette.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        remaining == 0 ? palette.success : palette.accent,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (dispensations.isNotEmpty) ...[
            Divider(height: 24, color: palette.border),
            ...dispensations.map((disp) {
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text(
                          '${disp.pharmacyName ?? 'Farmacia Autorizada'} (${disp.mode == 'full' ? 'Total' : 'Parcial'})',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: palette.textPrimary,
                          ),
                        ),
                        if (disp.dispensedAt != null)
                          Text(
                            disp.dispensedAt!,
                            style: TextStyle(
                              fontSize: 11,
                              color: palette.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    if (disp.dispensedByName != null)
                      Text(
                        'Farmacéutico: ${disp.dispensedByName}',
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                    if (disp.notes != null && disp.notes!.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Notas: ${disp.notes}',
                          style: TextStyle(fontSize: 12, color: palette.textSecondary),
                        ),
                      ),
                    if (disp.items.any((it) => it.lotNumber != null && it.lotNumber!.trim().isNotEmpty))
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Lotes: ${disp.items.where((it) => it.lotNumber != null && it.lotNumber!.trim().isNotEmpty).map((it) => it.lotNumber).join(', ')}',
                          style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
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

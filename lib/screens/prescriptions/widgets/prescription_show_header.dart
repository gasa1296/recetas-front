import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../config/theme.dart';
import '../../../models/prescription.dart';
import 'prescription_status_badge.dart';

class PrescriptionShowHeader extends StatelessWidget {
  final Prescription? prescription;
  final VoidCallback onSaveAsTemplate;

  const PrescriptionShowHeader({
    super.key,
    required this.prescription,
    required this.onSaveAsTemplate,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INFORMACIÓN DE LA RECETA',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Detalles de la receta',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: palette.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (prescription != null)
                      PrescriptionStatusBadge.fromPrescription(
                        prescription!,
                        fontSize: 11,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (prescription != null)
                      OutlinedButton.icon(
                        onPressed: onSaveAsTemplate,
                        icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: palette.surfaceMuted,
                          foregroundColor: palette.primary,
                          side: BorderSide(color: palette.border),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        label: const Text('Guardar como plantilla', style: TextStyle(fontSize: 12)),
                      ),
                    OutlinedButton(
                      onPressed: () => context.go('/prescriptions'),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: palette.surfaceMuted,
                        foregroundColor: palette.textPrimary,
                        side: BorderSide(color: palette.border),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      child: const Text('Volver a la lista', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INFORMACIÓN DE LA RECETA',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Detalles de la receta',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: palette.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        if (prescription != null) ...[
                          PrescriptionStatusBadge.fromPrescription(prescription!),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: onSaveAsTemplate,
                            icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: palette.surfaceMuted,
                              foregroundColor: palette.primary,
                              side: BorderSide(color: palette.border),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            ),
                            label: const Text('Guardar como plantilla'),
                          ),
                        ],
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: () => context.go('/prescriptions'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: palette.surfaceMuted,
                            foregroundColor: palette.textPrimary,
                            side: BorderSide(color: palette.border),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          child: const Text('Volver a la lista'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

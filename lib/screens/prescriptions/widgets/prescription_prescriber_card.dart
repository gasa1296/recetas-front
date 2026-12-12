import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/prescription.dart';

class PrescriptionPrescriberCard extends StatelessWidget {
  final Prescription prescription;

  const PrescriptionPrescriberCard({super.key, required this.prescription});

  Widget _infoItem(BuildContext context, String label, String value, {bool mono = false}) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: palette.primary, letterSpacing: 0.8),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: palette.textPrimary,
              fontFamily: mono ? 'monospace' : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final p = prescription;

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
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Información del prescriptor',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: palette.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _infoItem(context, 'Doctor', p.user?.fullName ?? ''),
          if (p.user?.identification.isNotEmpty == true)
            _infoItem(context, 'Cédula de Identidad', p.user!.identification, mono: true),
          if (p.specialty?.identification.medicRegistration.isNotEmpty == true)
            _infoItem(context, 'Registro MPPS', p.specialty!.identification.medicRegistration, mono: true),
          if (p.specialty?.name.isNotEmpty == true)
            _infoItem(context, 'Especialidad', p.specialty!.name),
          if (p.room != null) ...[
            _infoItem(context, 'Consultorio', p.room!.name),
            if (p.room!.identification.isNotEmpty)
              _infoItem(context, 'RIF del Establecimiento', p.room!.identification, mono: true),
            if (p.room!.address.isNotEmpty)
              _infoItem(context, 'Dirección del Establecimiento', p.room!.address),
          ],
        ],
      ),
    );
  }
}

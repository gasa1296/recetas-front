import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../config/theme.dart';
import '../../../models/patient.dart';

class PrescriptionPatientCard extends StatelessWidget {
  final Patient? patient;

  const PrescriptionPatientCard({
    super.key,
    required this.patient,
  });

  Widget _infoItem(CreaMedPalette palette, String label, String value, {bool mono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: palette.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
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

    if (patient == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.border),
        ),
        child: Text('Sin datos del paciente', style: TextStyle(color: palette.textSecondary)),
      );
    }

    final p = patient!;
    final fullName = '${p.firstName} ${p.lastName}'.trim();
    final genderStr = p.gender == 'M' ? 'Masculino' : (p.gender == 'F' ? 'Femenino' : (p.gender.isNotEmpty ? p.gender : '-'));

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
                  color: palette.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.person_outline_rounded, color: palette.accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Información del paciente',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              if (p.id != null)
                TextButton.icon(
                  onPressed: () => context.go('/patients/${p.id}/record'),
                  icon: const Icon(Icons.folder_shared_outlined, size: 16),
                  label: const Text('Expediente 360°', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _infoItem(palette, 'Nombre completo', fullName.isNotEmpty ? fullName : '-'),
          if (p.identification.isNotEmpty)
            _infoItem(palette, 'Cédula / Identificación', p.identification, mono: true),
          if (p.email.isNotEmpty)
            _infoItem(palette, 'Correo electrónico', p.email),
          if (genderStr != '-')
            _infoItem(palette, 'Género', genderStr),
          if (p.birthDate != null && p.birthDate!.isNotEmpty)
            _infoItem(palette, 'Fecha de nacimiento', p.birthDate!),
          if (p.phone.isNotEmpty)
            _infoItem(palette, 'Teléfonos', p.phone.join(', ')),
        ],
      ),
    );
  }
}

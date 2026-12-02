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

  Widget _infoItem(String label, String value, {bool mono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.brandSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppTheme.brandText,
              fontFamily: mono ? 'monospace' : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (patient == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.brandSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.brandBorder),
        ),
        child: const Text('Sin datos del paciente'),
      );
    }

    final p = patient!;
    final fullName = '${p.firstName} ${p.lastName}'.trim();
    final genderStr = p.gender == 'M' ? 'Masculino' : (p.gender == 'F' ? 'Femenino' : (p.gender.isNotEmpty ? p.gender : '-'));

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
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.person_outline_rounded, color: Color(0xFF2563EB), size: 20),
              ),
              const SizedBox(width: 10),
              const Text(
                'Información del paciente',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.brandPrimary,
                ),
              ),
              const Spacer(),
              if (p.id != null)
                TextButton.icon(
                  onPressed: () => context.go('/patients/${p.id}/record'),
                  icon: const Icon(Icons.folder_shared_outlined, size: 16),
                  label: const Text('Expediente 360°', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _infoItem('Nombre completo', fullName.isNotEmpty ? fullName : '-'),
          if (p.identification.isNotEmpty)
            _infoItem('Cédula / Identificación', p.identification, mono: true),
          if (p.email.isNotEmpty)
            _infoItem('Correo electrónico', p.email),
          if (genderStr != '-')
            _infoItem('Género', genderStr),
          if (p.birthDate != null && p.birthDate!.isNotEmpty)
            _infoItem('Fecha de nacimiento', p.birthDate!),
          if (p.phone.isNotEmpty)
            _infoItem('Teléfonos', p.phone.join(', ')),
        ],
      ),
    );
  }
}

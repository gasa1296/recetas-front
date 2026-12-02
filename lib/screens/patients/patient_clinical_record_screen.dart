import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/clinical_record.dart';
import '../../providers/prescriptions_provider.dart';
import '../../services/patient_service.dart';
import '../prescriptions/widgets/prescription_status_badge.dart';

class PatientClinicalRecordScreen extends StatefulWidget {
  final int patientId;
  final PatientService? patientService;

  const PatientClinicalRecordScreen({
    super.key,
    required this.patientId,
    this.patientService,
  });

  @override
  State<PatientClinicalRecordScreen> createState() =>
      _PatientClinicalRecordScreenState();
}

class _PatientClinicalRecordScreenState
    extends State<PatientClinicalRecordScreen> {
  late final PatientService _patientService =
      widget.patientService ?? PatientService();

  PatientClinicalRecord? _record;
  bool _loading = true;
  bool _cloning = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadRecord();
  }

  Future<void> _loadRecord() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final data = await _patientService.getClinicalRecord(widget.patientId);
      if (mounted) {
        setState(() {
          _record = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _repeatPrescription(int prescriptionId) async {
    setState(() => _cloning = true);
    try {
      final cloned = await context
          .read<PrescriptionsProvider>()
          .clonePrescription(prescriptionId);
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tratamiento duplicado como borrador editable.'),
            backgroundColor: Color(0xFF166534),
          ),
        );
        context.go('/prescriptions/${cloned.id}/edit');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al repetir receta: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _cloning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error, style: const TextStyle(color: AppTheme.brandError)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadRecord,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final record = _record!;
    final p = record.patient;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.14),
                child: Text(
                  p.firstName.isNotEmpty ? p.firstName[0].toUpperCase() : 'P',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.brandAccent,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'EXPEDIENTE CLÍNICO 360°',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brandSecondary,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.firstName} ${p.lastName}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.brandPrimary,
                      ),
                    ),
                    Text(
                      'C.I.: ${p.identification} · ${p.email}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.brandTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.go('/patients/${widget.patientId}/examinations'),
                    icon: const Icon(Icons.biotech_outlined, size: 17),
                    label: Text('Exámenes (${record.examinationsCount})'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.go('/patients/${widget.patientId}/media'),
                    icon: const Icon(Icons.photo_library_outlined, size: 17),
                    label: Text('Multimedia (${record.mediaCount})'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => context
                        .go('/prescriptions/create?patient_id=${widget.patientId}'),
                    icon: const Icon(Icons.add, size: 17),
                    label: const Text('Nueva Receta'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _metricCard(
              'IMC Reciente',
              record.latestBmi != null
                  ? '${record.latestBmi} (${record.bmiCategory ?? ''})'
                  : 'Sin registro',
              Icons.monitor_weight_outlined,
            ),
            _metricCard(
              'Recetas Emitidas',
              '${record.prescriptionsCount}',
              Icons.description_outlined,
            ),
            _metricCard(
              'Citas Registradas',
              '${record.appointmentsCount}',
              Icons.calendar_month_outlined,
            ),
            _metricCard(
              'Alergias Reportadas',
              record.knownAllergies.isEmpty
                  ? 'Ninguna conocida'
                  : record.knownAllergies.join(', '),
              Icons.warning_amber_rounded,
              highlightError: record.knownAllergies.isNotEmpty,
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (record.vitalsTimeline.isNotEmpty) ...[
          Container(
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
                  'Evolución de Signos Vitales e IMC',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.brandPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...record.vitalsTimeline.map((pt) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.brandBorder),
                    ),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: [
                        Text(
                          'Receta #${pt.prescriptionId}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.brandPrimary,
                          ),
                        ),
                        if (pt.pressure != null)
                          Text('PA: ${pt.pressure} mmHg'),
                        if (pt.weight != null) Text('Peso: ${pt.weight} kg'),
                        if (pt.bmi != null) Text('IMC: ${pt.bmi}'),
                        if (pt.temp != null) Text('Temp: ${pt.temp} °C'),
                        if (pt.saturation != null)
                          Text('SpO₂: ${pt.saturation}%'),
                        if (pt.ppm != null) Text('FC: ${pt.ppm} lpm'),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        Container(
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
                'Historial de Prescripciones (Repetición Rápida)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.brandPrimary,
                ),
              ),
              const SizedBox(height: 12),
              if (record.recentPrescriptions.isEmpty)
                const Text(
                  'Este paciente aún no registra prescripciones.',
                  style: TextStyle(color: AppTheme.brandTextSecondary),
                )
              else
                ...record.recentPrescriptions.map((rx) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.brandBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Récipe #${rx.id}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.brandPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  PrescriptionStatusBadge.fromPrescription(
                                    rx,
                                    fontSize: 10,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                rx.diagnostic ?? 'Sin diagnóstico registrado',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.brandText,
                                ),
                              ),
                              if (rx.medicaments != null &&
                                  rx.medicaments!.isNotEmpty)
                                Text(
                                  rx.medicaments!
                                      .map((m) => m.activeIngredient)
                                      .join(', '),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.brandTextSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: () =>
                                  context.go('/prescriptions/${rx.id}'),
                              child: const Text('Ver'),
                            ),
                            ElevatedButton.icon(
                              onPressed: (_cloning || rx.id == null)
                                  ? null
                                  : () => _repeatPrescription(rx.id!),
                              icon: const Icon(Icons.repeat, size: 16),
                              label: const Text('Repetir'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metricCard(
    String label,
    String value,
    IconData icon, {
    bool highlightError = false,
  }) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlightError ? const Color(0xFFFCA5A5) : AppTheme.brandBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 24,
            color: highlightError ? AppTheme.brandError : AppTheme.brandAccent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.brandTextSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: highlightError
                        ? AppTheme.brandError
                        : AppTheme.brandPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

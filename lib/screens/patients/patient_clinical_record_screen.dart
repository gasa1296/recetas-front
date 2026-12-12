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
    final palette = context.palette;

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
              Text(_error, style: TextStyle(color: palette.error)),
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
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 720;
            final identity = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: palette.accent.withValues(alpha: 0.14),
                  child: Text(
                    p.firstName.isNotEmpty ? p.firstName[0].toUpperCase() : 'P',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: palette.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EXPEDIENTE CLÍNICO 360°',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: palette.textSecondary,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p.firstName} ${p.lastName}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        'C.I.: ${p.identification} · ${p.email}',
                        style: TextStyle(
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );

            final actions = Wrap(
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
            );

            return Container(
              width: double.infinity,
              padding: EdgeInsets.all(isCompact ? 16 : 24),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.border),
              ),
              child: isCompact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        identity,
                        const SizedBox(height: 14),
                        actions,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: identity),
                        const SizedBox(width: 16),
                        actions,
                      ],
                    ),
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth < 560
                ? constraints.maxWidth
                : 260.0;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _metricCard(
                  palette,
                  'IMC Reciente',
                  record.latestBmi != null
                      ? '${record.latestBmi} (${record.bmiCategory ?? ''})'
                      : 'Sin registro',
                  Icons.monitor_weight_outlined,
                  width: cardWidth,
                ),
                _metricCard(
                  palette,
                  'Recetas Emitidas',
                  '${record.prescriptionsCount}',
                  Icons.description_outlined,
                  width: cardWidth,
                ),
                _metricCard(
                  palette,
                  'Citas Registradas',
                  '${record.appointmentsCount}',
                  Icons.calendar_month_outlined,
                  width: cardWidth,
                ),
                _metricCard(
                  palette,
                  'Alergias Reportadas',
                  record.knownAllergies.isEmpty
                      ? 'Ninguna conocida'
                      : record.knownAllergies.join(', '),
                  Icons.warning_amber_rounded,
                  highlightError: record.knownAllergies.isNotEmpty,
                  width: cardWidth,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        if (record.vitalsTimeline.isNotEmpty) ...[
          Container(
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
                Text(
                  'Evolución de Signos Vitales e IMC',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...record.vitalsTimeline.map((pt) {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.surfaceMuted,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: palette.border),
                    ),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: [
                        Text(
                          'Receta #${pt.prescriptionId}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                        if (pt.pressure != null)
                          Text('PA: ${pt.pressure} mmHg', style: TextStyle(color: palette.textPrimary)),
                        if (pt.weight != null)
                          Text('Peso: ${pt.weight} kg', style: TextStyle(color: palette.textPrimary)),
                        if (pt.bmi != null)
                          Text('IMC: ${pt.bmi}', style: TextStyle(color: palette.textPrimary)),
                        if (pt.temp != null)
                          Text('Temp: ${pt.temp} °C', style: TextStyle(color: palette.textPrimary)),
                        if (pt.saturation != null)
                          Text('SpO₂: ${pt.saturation}%', style: TextStyle(color: palette.textPrimary)),
                        if (pt.ppm != null)
                          Text('FC: ${pt.ppm} lpm', style: TextStyle(color: palette.textPrimary)),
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
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Historial de Prescripciones (Repetición Rápida)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              if (record.recentPrescriptions.isEmpty)
                Text(
                  'Este paciente aún no registra prescripciones.',
                  style: TextStyle(color: palette.textSecondary),
                )
              else
                ...record.recentPrescriptions.map((rx) {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.border),
                    ),
                    child: LayoutBuilder(
                      builder: (context, rowConstraints) {
                        final stack = rowConstraints.maxWidth < 520;
                        final info = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(
                                  'Récipe #${rx.id}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                PrescriptionStatusBadge.fromPrescription(
                                  rx,
                                  fontSize: 10,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              rx.diagnostic ?? 'Sin diagnóstico registrado',
                              style: TextStyle(
                                fontSize: 13,
                                color: palette.textPrimary,
                              ),
                            ),
                            if (rx.medicaments != null && rx.medicaments!.isNotEmpty)
                              Text(
                                rx.medicaments!.map((m) => m.activeIngredient).join(', '),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: palette.textSecondary,
                                ),
                              ),
                          ],
                        );

                        final rxActions = Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: () => context.go('/prescriptions/${rx.id}'),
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
                        );

                        if (stack) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              info,
                              const SizedBox(height: 10),
                              rxActions,
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: info),
                            const SizedBox(width: 12),
                            rxActions,
                          ],
                        );
                      },
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildExaminationsSection(palette, record),
        const SizedBox(height: 20),
        _buildAppointmentsSection(palette, record),
        const SizedBox(height: 20),
        _buildMediaSection(palette, record),
      ],
    );
  }

  Widget _buildExaminationsSection(CreaMedPalette palette, PatientClinicalRecord record) {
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
              Expanded(
                child: Text(
                  'Exámenes Clínicos Recientes',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.textPrimary),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/patients/${widget.patientId}/examinations'),
                child: const Text('Ver todos'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (record.examinations.isEmpty)
            Text('No hay exámenes registrados.', style: TextStyle(color: palette.textSecondary))
          else
            ...record.examinations.map((exam) => Container(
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
                      Text(exam.name, style: TextStyle(fontWeight: FontWeight.bold, color: palette.textPrimary)),
                      const SizedBox(height: 2),
                      Text(
                        '${exam.prettyType} · ${exam.prettyStatus}${exam.laboratoryName != null ? ' · ${exam.laboratoryName}' : ''}',
                        style: TextStyle(fontSize: 12, color: palette.textSecondary),
                      ),
                      if (exam.findings != null && exam.findings!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(exam.findings!, style: TextStyle(fontSize: 12.5, color: palette.textPrimary)),
                      ],
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  Widget _buildAppointmentsSection(CreaMedPalette palette, PatientClinicalRecord record) {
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
              Expanded(
                child: Text(
                  'Citas y Controles Clínicos',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.textPrimary),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/appointments'),
                child: const Text('Ir a agenda'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (record.appointments.isEmpty)
            Text('No hay citas registradas.', style: TextStyle(color: palette.textSecondary))
          else
            ...record.appointments.map((app) => Container(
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
                      Text(
                        app.reason?.isNotEmpty == true ? app.reason! : 'Consulta de control',
                        style: TextStyle(fontWeight: FontWeight.bold, color: palette.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Estado: ${app.status}${app.startsAt != null ? ' · ${app.startsAt!.toLocal()}' : ''}',
                        style: TextStyle(fontSize: 12, color: palette.textSecondary),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  Widget _buildMediaSection(CreaMedPalette palette, PatientClinicalRecord record) {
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
              Expanded(
                child: Text(
                  'Multimedia Clínica',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.textPrimary),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/patients/${widget.patientId}/media'),
                child: const Text('Abrir galería'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (record.media.isEmpty)
            Text('No hay archivos multimedia registrados.', style: TextStyle(color: palette.textSecondary))
          else
            ...record.media.map((m) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.surfaceMuted,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: palette.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        m.isVideo ? Icons.videocam_outlined : Icons.image_outlined,
                        color: palette.accent,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.title?.isNotEmpty == true ? m.title! : m.filename,
                              style: TextStyle(fontWeight: FontWeight.bold, color: palette.textPrimary),
                            ),
                            Text(
                              '${m.prettyCategory}${m.evolutionStage != null && m.prettyEvolutionStage.isNotEmpty ? ' · ${m.prettyEvolutionStage}' : ''}',
                              style: TextStyle(fontSize: 12, color: palette.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  Widget _metricCard(
    CreaMedPalette palette,
    String label,
    String value,
    IconData icon, {
    bool highlightError = false,
    double width = 260,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlightError ? palette.error.withValues(alpha: 0.6) : palette.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 24,
            color: highlightError ? palette.error : palette.accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: palette.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: highlightError ? palette.error : palette.textPrimary,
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

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/examination.dart';
import '../../models/patient.dart';
import '../../providers/examinations_provider.dart';
import '../../services/patient_service.dart';
import '../../widgets/examination_form_dialog.dart';
import '../../widgets/examination_viewer_dialog.dart';

class PatientExaminationsScreen extends StatefulWidget {
  final int? initialPatientId;
  final PatientService? patientService;

  const PatientExaminationsScreen({
    super.key,
    this.initialPatientId,
    this.patientService,
  });

  @override
  State<PatientExaminationsScreen> createState() => _PatientExaminationsScreenState();
}

class _PatientExaminationsScreenState extends State<PatientExaminationsScreen> {
  late final PatientService _patientService = widget.patientService ?? PatientService();

  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _loadingPatients = true;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    try {
      final paged = await _patientService.list();
      if (mounted) {
        setState(() {
          _patients = paged.items;
          _loadingPatients = false;

          if (widget.initialPatientId != null) {
            _selectedPatient = _patients.where((p) => p.id == widget.initialPatientId).firstOrNull;
          }
          if (_selectedPatient == null && _patients.isNotEmpty) {
            _selectedPatient = _patients.first;
          }
        });

        if (_selectedPatient != null) {
          context.read<ExaminationsProvider>().setPatient(_selectedPatient!.id!);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingPatients = false);
      }
    }
  }

  Future<void> _openCreateModal() async {
    if (_selectedPatient == null) return;

    final data = await showDialog<ExaminationFormData>(
      context: context,
      builder: (ctx) => const ExaminationFormDialog(),
    );

    if (data != null && mounted) {
      final provider = context.read<ExaminationsProvider>();
      try {
        await provider.createExamination(
          name: data.name,
          type: data.type,
          examinedAt: data.examinedAt,
          laboratoryName: data.laboratoryName,
          findings: data.findings,
          status: data.status,
          fileBytes: data.fileBytes,
          filename: data.filename,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Examen registrado con éxito!'),
              backgroundColor: Color(0xFF166534),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al registrar examen: $e')),
          );
        }
      }
    }
  }

  Future<void> _openEditModal(Examination exam) async {
    if (_selectedPatient == null) return;

    final data = await showDialog<ExaminationFormData>(
      context: context,
      builder: (ctx) => ExaminationFormDialog(examination: exam),
    );

    if (data != null && mounted) {
      final provider = context.read<ExaminationsProvider>();
      try {
        await provider.updateExamination(
          exam.id,
          name: data.name,
          type: data.type,
          examinedAt: data.examinedAt,
          laboratoryName: data.laboratoryName,
          findings: data.findings,
          status: data.status,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Examen actualizado con éxito.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al actualizar examen: $e')),
          );
        }
      }
    }
  }

  void _openViewerModal(Examination exam) {
    if (_selectedPatient == null) return;
    showDialog(
      context: context,
      builder: (ctx) => ExaminationViewerDialog(
        patientId: _selectedPatient!.id!,
        examination: exam,
      ),
    );
  }

  Future<void> _deleteExamination(Examination exam) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Registro de Examen'),
        content: Text('¿Está seguro de eliminar el registro de "${exam.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.brandError, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<ExaminationsProvider>().deleteExamination(exam.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Examen eliminado.')),
        );
      }
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'laboratory':
        return Icons.biotech;
      case 'imaging':
        return Icons.radar;
      case 'cardiology':
        return Icons.favorite_outline;
      case 'pathology':
        return Icons.science_outlined;
      default:
        return Icons.assignment_outlined;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'laboratory':
        return const Color(0xFF0284C7);
      case 'imaging':
        return const Color(0xFFD97706);
      case 'cardiology':
        return const Color(0xFFE11D48);
      case 'pathology':
        return const Color(0xFF9333EA);
      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExaminationsProvider>();

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(provider),
                const SizedBox(height: 16),
                _buildFilterChips(provider),
                const SizedBox(height: 20),
                if (provider.loading && provider.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.items.isEmpty)
                  _buildEmptyState()
                else
                  _buildExaminationsList(provider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ExaminationsProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 650;
        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'HISTORIAL CLÍNICO DIAGNÓSTICO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.brandSecondary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Exámenes y Laboratorios en PDF / Imagen',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _selectedPatient != null ? _openCreateModal : null,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Registrar Examen'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.brandPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                  ),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'HISTORIAL CLÍNICO DIAGNÓSTICO',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.brandSecondary,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Exámenes y Laboratorios en PDF / Imagen',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: _selectedPatient != null ? _openCreateModal : null,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Registrar Examen'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.brandPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              // Patient selector and quick stats
              Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person_pin, color: AppTheme.brandPrimaryLight, size: 22),
                      const SizedBox(width: 8),
                      const Text('Paciente:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(width: 8),
                      if (_loadingPatients)
                        const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 260),
                          child: DropdownButton<int>(
                            value: _selectedPatient?.id,
                            isExpanded: true,
                            items: _patients.map((p) {
                              return DropdownMenuItem<int>(
                                value: p.id,
                                child: Text(
                                  '${p.firstName} ${p.lastName} (${p.identification})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (id) {
                              if (id != null) {
                                final p = _patients.firstWhere((pat) => pat.id == id);
                                setState(() => _selectedPatient = p);
                                provider.setPatient(p.id!);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _buildStatBadge('Laboratorio', provider.totalLaboratory, const Color(0xFF0284C7)),
                      _buildStatBadge('Imagen / Eco', provider.totalImaging, const Color(0xFFD97706)),
                      _buildStatBadge('Cardiología', provider.totalCardiology, const Color(0xFFE11D48)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatBadge(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Widget _buildFilterChips(ExaminationsProvider provider) {
    final types = [
      {'label': 'Todos los tipos', 'value': null},
      {'label': 'Laboratorio Clínico', 'value': 'laboratory'},
      {'label': 'Imagenología / Eco', 'value': 'imaging'},
      {'label': 'Cardiología', 'value': 'cardiology'},
      {'label': 'Anatomía Patológica', 'value': 'pathology'},
      {'label': 'Otros', 'value': 'other'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: types.map((t) {
          final isSelected = provider.typeFilter == t['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(t['label'] as String),
              selected: isSelected,
              onSelected: (_) => provider.setTypeFilter(t['value']),
              selectedColor: AppTheme.brandAccent.withValues(alpha: 0.15),
              checkmarkColor: AppTheme.brandAccent,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.brandAccent : AppTheme.brandTextSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildExaminationsList(ExaminationsProvider provider) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (ctx, index) {
        final exam = provider.items[index];
        return _buildExaminationCard(exam);
      },
    );
  }

  Widget _buildExaminationCard(Examination exam) {
    final dateStr = exam.examinedAt != null
        ? DateFormat('dd/MM/yyyy').format(exam.examinedAt!)
        : 'Fecha no registrada';
    final typeColor = _getTypeColor(exam.type);
    final typeIcon = _getTypeIcon(exam.type);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type icon avatar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(typeIcon, color: typeColor, size: 28),
          ),
          const SizedBox(width: 16),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          exam.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.brandText),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: typeColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            exam.prettyType,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: typeColor),
                          ),
                        ),
                      ],
                    ),
                    Text(dateStr, style: const TextStyle(fontSize: 12, color: AppTheme.brandSecondary)),
                  ],
                ),
                if (exam.laboratoryName != null && exam.laboratoryName!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.business_outlined, size: 14, color: AppTheme.brandSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          exam.laboratoryName!,
                          style: const TextStyle(fontSize: 12, color: AppTheme.brandSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (exam.findings != null && exam.findings!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    exam.findings!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary, height: 1.3),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    if (exam.filesCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.attach_file, size: 14, color: AppTheme.brandPrimary),
                            const SizedBox(width: 4),
                            Text(
                              '${exam.filesCount} ${exam.filesCount == 1 ? 'adjunto' : 'adjuntos'}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton.icon(
                          onPressed: () => _openViewerModal(exam),
                          icon: const Icon(Icons.visibility, size: 16),
                          label: const Text('Ver'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          tooltip: 'Editar',
                          onPressed: () => _openEditModal(exam),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.brandError),
                          tooltip: 'Eliminar',
                          onPressed: () => _deleteExamination(exam),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.assignment_late_outlined, size: 54, color: AppTheme.brandSecondary),
          const SizedBox(height: 16),
          const Text(
            'Sin exámenes registrados',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.brandText),
          ),
          const SizedBox(height: 6),
          const Text(
            'No se encontraron estudios de laboratorio, imagenología o cardiología registrados para este paciente.',
            style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _selectedPatient != null ? _openCreateModal : null,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Registrar Primer Examen'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandPrimary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

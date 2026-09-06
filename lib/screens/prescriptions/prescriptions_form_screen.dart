import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/patient.dart';
import '../../models/prescription.dart';
import '../../models/room.dart';
import '../../models/medicament.dart';
import '../../models/prescription_template.dart';
import '../../services/patient_service.dart';
import '../../services/room_service.dart';
import '../../services/general_service.dart';
import '../../providers/prescriptions_provider.dart';
import '../../providers/templates_provider.dart';
import '../../widgets/patient_selector.dart';
import '../../widgets/medicament_selector.dart';
import '../../widgets/phone_list_field.dart';
import '../../widgets/api_error_banner.dart';
import '../patients/patient_examinations_screen.dart';

class PrescriptionsFormScreen extends StatefulWidget {
  final int? id;
  final int? templateId;
  final int? patientId;
  final int? roomId;

  const PrescriptionsFormScreen({
    super.key,
    this.id,
    this.templateId,
    this.patientId,
    this.roomId,
  });

  @override
  State<PrescriptionsFormScreen> createState() => _PrescriptionsFormScreenState();
}

class _PrescriptionsFormScreenState extends State<PrescriptionsFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  late Prescription _form;
  late Patient _patientForm;
  List<Room> _rooms = [];
  Map<String, String> _genders = {};
  bool _loading = false;
  bool _initialized = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _form = Prescription(
      temp: '', weight: '', height: '', pressure: '',
      saturation: '', ppm: '', allergy: '', diagnostic: '',
      diet: '', comments: '', medicaments: [],
    );
    _patientForm = Patient(
      firstName: '', lastName: '', identification: '',
      email: '', phone: [], gender: '', birthDate: null,
    );
    _loadData();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _birthDateController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    super.dispose();
  }

  void _setPatientForm(Patient patient) {
    _patientForm = patient;
    _firstNameController.text = patient.firstName;
    _lastNameController.text = patient.lastName;
    _emailController.text = patient.email;
    _birthDateController.text = patient.birthDate ?? '';
  }

  void _setPressure(String? pressure) {
    if (pressure != null && pressure.trim().isNotEmpty) {
      final parts = pressure.split('/');
      _systolicController.text = parts[0].trim();
      if (parts.length > 1) {
        _diastolicController.text = parts[1].trim();
      } else {
        _diastolicController.text = '';
      }
    } else {
      _systolicController.text = '';
      _diastolicController.text = '';
    }
  }

  void _updatePressure() {
    final sys = _systolicController.text.trim();
    final dia = _diastolicController.text.trim();
    _form = _form.copyWith(pressure: (sys.isEmpty && dia.isEmpty) ? '' : '$sys/$dia');
  }

  Future<void> _pickBirthDate() async {
    final currentParsed = _patientForm.birthDateAsDateTime;
    final initial = currentParsed ?? DateTime(1990, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(DateTime.now()) ? DateTime.now() : initial,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final formatted = _formatBirthDate(picked);
      setState(() {
        _patientForm = _patientForm.copyWith(birthDate: formatted);
        _birthDateController.text = formatted;
      });
    }
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final roomService = RoomService();
      final generalService = GeneralService();

      final results = await Future.wait([
        roomService.list().catchError((_) => <Room>[]),
        generalService.listGenders().catchError((_) => <String, String>{
          'male': 'Masculino',
          'female': 'Femenino',
          'other': 'Otro',
        }),
      ]);

      _rooms = results[0] as List<Room>;
      _genders = results[1] as Map<String, String>;

      if (_rooms.isNotEmpty && _form.roomId == null && widget.roomId == null) {
        _form = _form.copyWith(roomId: _rooms.first.id);
      }

      if (widget.id != null && mounted) {
        final prescription = await context.read<PrescriptionsProvider>().loadPrescription(widget.id!);
        _form = prescription;
        _setPressure(prescription.pressure);
        if (prescription.patient != null) {
          _setPatientForm(prescription.patient!);
        }
      } else if (widget.templateId != null && mounted) {
        await _applyTemplateById(widget.templateId!);
      } else if (widget.patientId != null && mounted) {
        final patientService = PatientService();
        final p = await patientService.get(widget.patientId!);
        _setPatientForm(p);
        _form = _form.copyWith(patientId: p.id, roomId: widget.roomId);
      } else if (widget.roomId != null) {
        _form = _form.copyWith(roomId: widget.roomId);
      }
      setState(() => _initialized = true);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _initialized = true;
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  void _addMedicament(Medicament med) {
    setState(() {
      _form = _form.copyWith(
        medicaments: [
          ...?_form.medicaments,
          PrescriptionMedicament(
            id: med.id,
            activeIngredient: med.activeIngredient,
            concentration: med.concentration,
            type: med.type,
            group: med.group,
            dosage: '',
            frequency: '',
            duration: '',
          ),
        ],
      );
    });
  }

  void _removeMedicament(int index) {
    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
    meds.removeAt(index);
    setState(() => _form = _form.copyWith(medicaments: meds));
  }

  Future<void> _applyTemplateById(int templateId) async {
    final template = await context.read<TemplatesProvider>().loadTemplate(templateId);
    _applyTemplate(template);
  }

  void _applyTemplate(PrescriptionTemplate template) {
    final meds = (template.medicaments ?? [])
        .map((m) => PrescriptionMedicament(
              id: m.id,
              activeIngredient: m.activeIngredient,
              concentration: m.concentration,
              type: m.type,
              group: m.group,
              dosage: m.dosage,
              frequency: m.frequency,
              duration: m.duration,
              medicamentQuantity: m.medicamentQuantity,
              recommendedBrand: m.recommendedBrand,
            ))
        .toList();
    setState(() => _form = _form.copyWith(medicaments: meds));
  }

  Future<void> _openTemplatePicker() async {
    final provider = context.read<TemplatesProvider>();
    await provider.fetchTemplates();
    if (!mounted) return;

    final template = await showModalBottomSheet<PrescriptionTemplate>(
      context: context,
      builder: (ctx) => SafeArea(
        child: provider.items.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No hay plantillas disponibles.', textAlign: TextAlign.center),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Seleccionar plantilla',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
                    ),
                  ),
                  ...provider.items.map((t) => ListTile(
                        title: Text(t.name ?? ''),
                        subtitle: Text('${t.medicaments?.length ?? 0} medicamento(s)'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(ctx, t),
                      )),
                ],
              ),
      ),
    );
    if (template != null) _applyTemplate(template);
  }

  Future<void> _handleSubmit() async {
    _formKey.currentState?.save();

    final dateText = _birthDateController.text.trim();
    if (dateText.isNotEmpty && _patientForm.birthDate != dateText) {
      _patientForm = _patientForm.copyWith(birthDate: dateText);
    }

    if (!_formKey.currentState!.validate()) return;

    if (_patientForm.birthDateAsDateTime == null) {
      setState(() => _error = 'La fecha de nacimiento es obligatoria.');
      return;
    }

    if (_form.roomId == null) {
      setState(() => _error = 'Debe seleccionar un consultorio.');
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      int? patientId = _form.patientId;

      if (patientId == null) {
        final svc = PatientService();
        final created = await svc.create(_patientForm);
        patientId = created.id;
      } else if (_patientForm.id != null) {
        final svc = PatientService();
        await svc.update(_patientForm.id!, _patientForm);
      }

      final sys = _systolicController.text.trim();
      final dia = _diastolicController.text.trim();
      final pressure = (sys.isEmpty && dia.isEmpty) ? '' : '$sys/$dia';

      final prescription = _form.copyWith(
        patientId: patientId,
        pressure: pressure,
      );
      if (!mounted) return;
      final result = await context.read<PrescriptionsProvider>().savePrescription(widget.id, prescription);

      if (mounted && context.mounted) context.go('/prescriptions/${result.id}');
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          if (_error.isNotEmpty) _buildError(),
          Form(
            key: _formKey,
            child: Column(
              children: [
                _buildPatientSection(),
                const SizedBox(height: 20),
                _buildClinicalContextSection(),
                const SizedBox(height: 20),
                _buildVitalSignsSection(),
                const SizedBox(height: 20),
                _buildDiagnosisSection(),
                const SizedBox(height: 20),
                _buildMedicamentsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 650;
        final buttons = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (widget.id == null)
              OutlinedButton.icon(
                onPressed: _openTemplatePicker,
                icon: const Icon(Icons.bookmark_outline, size: 18),
                label: const Text('Cargar plantilla'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFF0F9FF),
                  foregroundColor: AppTheme.brandPrimary,
                  side: const BorderSide(color: AppTheme.brandBorder),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            OutlinedButton(
              onPressed: () => context.go('/prescriptions'),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFF1F5F9),
                foregroundColor: AppTheme.brandPrimary,
                side: const BorderSide(color: AppTheme.brandBorder),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text('Volver a la lista'),
            ),
          ],
        );

        final titleColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'INTERFAZ CLÍNICA',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandSecondary, letterSpacing: 1.5),
            ),
            const SizedBox(height: 6),
            Text(
              widget.id != null ? 'Editar receta' : 'Crear receta',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
            ),
            const SizedBox(height: 6),
            const Text(
              'Secciones claras de alto contraste para personal médico y mapeo de datos interoperables.',
              style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
            ),
          ],
        );

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
          ),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleColumn,
                    const SizedBox(height: 16),
                    buttons,
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: titleColumn),
                    const SizedBox(width: 16),
                    buttons,
                  ],
                ),
        );
      },
    );
  }

  Widget _buildError() {
    return ApiErrorBanner(
      error: _error,
      onDismiss: () => setState(() => _error = ''),
    );
  }

  Future<void> _viewPatientExaminations() async {
    final patientId = _form.patientId;
    if (patientId == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: PatientExaminationsScreen(initialPatientId: patientId),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, Widget? action, required List<Widget> children}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (action != null && isMobile) ...[
                Row(
                  children: [
                    Container(width: 4, height: 20, decoration: BoxDecoration(
                      color: AppTheme.brandPrimary,
                      borderRadius: BorderRadius.circular(2),
                    )),
                    const SizedBox(width: 10),
                    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary)),
                  ],
                ),
                const SizedBox(height: 8),
                action,
              ] else ...[
                Row(
                  children: [
                    Container(width: 4, height: 20, decoration: BoxDecoration(
                      color: AppTheme.brandPrimary,
                      borderRadius: BorderRadius.circular(2),
                    )),
                    const SizedBox(width: 10),
                    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary)),
                    if (action != null) ...[
                      const Spacer(),
                      action,
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        );
      },
    );
  }

  Widget _buildLabel(String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        required ? '$label *' : label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
      ),
    );
  }

  Widget _buildPatientSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 550;

        final nameField = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Nombre', required: true),
            TextFormField(
              controller: _firstNameController,
              onChanged: (v) => _patientForm = _patientForm.copyWith(firstName: v),
              validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
            ),
          ],
        );

        final lastNameField = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Apellido', required: true),
            TextFormField(
              controller: _lastNameController,
              onChanged: (v) => _patientForm = _patientForm.copyWith(lastName: v),
              validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
            ),
          ],
        );

        final emailField = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Correo electrónico'),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) => _patientForm = _patientForm.copyWith(email: v),
              validator: (v) {
                if (v != null && v.trim().isNotEmpty) {
                  final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                  if (!emailRegex.hasMatch(v.trim())) {
                    return 'Correo electrónico inválido';
                  }
                }
                return null;
              },
            ),
          ],
        );

        final genderField = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Género', required: true),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _patientForm.gender.isNotEmpty ? _patientForm.gender : null,
              items: _genders.entries.map((e) {
                return DropdownMenuItem(
                  value: e.key,
                  child: Text(e.value, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (v) => _patientForm = _patientForm.copyWith(gender: v ?? ''),
              validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
              decoration: const InputDecoration(hintText: 'Seleccionar género'),
            ),
          ],
        );

        final birthDateField = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Fecha de nacimiento', required: true),
            TextFormField(
              controller: _birthDateController,
              decoration: InputDecoration(
                hintText: 'AAAA-MM-DD',
                prefixIcon: const Icon(Icons.cake_outlined),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today_outlined),
                  tooltip: 'Seleccionar fecha',
                  onPressed: _pickBirthDate,
                ),
              ),
              keyboardType: TextInputType.datetime,
              onChanged: (v) {
                final trimmed = v.trim();
                setState(() {
                  _patientForm = _patientForm.copyWith(birthDate: trimmed.isEmpty ? null : trimmed);
                });
              },
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'La fecha de nacimiento es obligatoria';
                }
                try {
                  final d = DateTime.parse(v.trim());
                  if (d.isAfter(DateTime.now())) {
                    return 'La fecha no puede ser futura';
                  }
                } catch (_) {
                  return 'Formato inválido (AAAA-MM-DD)';
                }
                return null;
              },
            ),
          ],
        );

        final phoneField = PhoneListField(
          label: 'Teléfonos',
          phones: _patientForm.phone,
          onChanged: (v) => setState(() => _patientForm = _patientForm.copyWith(phone: v)),
        );

        return _buildSection(
          title: 'Paciente',
          action: _form.patientId != null
              ? TextButton.icon(
                  onPressed: _viewPatientExaminations,
                  icon: const Icon(Icons.biotech, size: 16),
                  label: const Text('Consultar Exámenes Previos'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.brandPrimary,
                  ),
                )
              : null,
          children: [
            PatientSelector(
              initialIdentification: _patientForm.identification,
              onSelected: (p) {
                setState(() {
                  _setPatientForm(p);
                  _form = _form.copyWith(patientId: p.id);
                });
              },
              onIdentificationChanged: (v) {
                if (_form.patientId != null) {
                  setState(() {
                    _setPatientForm(Patient(
                      identification: v, firstName: '', lastName: '',
                      email: '', phone: [], gender: '', birthDate: null,
                    ));
                    _form = _form.copyWith(patientId: null);
                  });
                } else {
                  setState(() => _patientForm = _patientForm.copyWith(identification: v));
                }
              },
            ),
            const SizedBox(height: 16),
            if (isMobile) ...[
              nameField,
              const SizedBox(height: 16),
              lastNameField,
              const SizedBox(height: 16),
              emailField,
              const SizedBox(height: 16),
              genderField,
              const SizedBox(height: 16),
              birthDateField,
              const SizedBox(height: 16),
              phoneField,
            ] else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: nameField),
                  const SizedBox(width: 12),
                  Expanded(child: lastNameField),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: emailField),
                  const SizedBox(width: 12),
                  Expanded(child: genderField),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: birthDateField),
                  const SizedBox(width: 12),
                  Expanded(child: phoneField),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  String _formatBirthDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Widget _buildClinicalContextSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return _buildSection(
          title: 'Contexto clínico',
          children: [
            SizedBox(
              width: constraints.maxWidth < 320 ? double.infinity : 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Consultorio', required: true),
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    initialValue: _form.roomId,
                    items: _rooms.map((r) {
                      return DropdownMenuItem(
                        value: r.id,
                        child: Text(r.name, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _form = _form.copyWith(roomId: v)),
                    validator: (v) => v == null ? 'Requerido' : null,
                    decoration: const InputDecoration(hintText: 'Seleccionar consultorio'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVitalSignsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fieldWidth = constraints.maxWidth < 400
            ? (constraints.maxWidth - 20).clamp(140.0, 180.0)
            : 180.0;

        return _buildSection(
          title: 'Signos vitales',
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _vitalField('Temperatura', _form.temp, (v) => _form = _form.copyWith(temp: v), unit: '°C', width: fieldWidth),
                _vitalField('Peso', _form.weight, (v) => _form = _form.copyWith(weight: v), unit: 'kg', width: fieldWidth),
                _vitalField('Altura', _form.height, (v) => _form = _form.copyWith(height: v), unit: 'cm', width: fieldWidth),
                _vitalField('Presión sistólica', null, (_) => _updatePressure(), controller: _systolicController, unit: 'mmHg', width: fieldWidth),
                _vitalField('Presión diastólica', null, (_) => _updatePressure(), controller: _diastolicController, unit: 'mmHg', width: fieldWidth),
                _vitalField('Saturación', _form.saturation, (v) => _form = _form.copyWith(saturation: v), unit: '%', width: fieldWidth),
                _vitalField('PPM', _form.ppm, (v) => _form = _form.copyWith(ppm: v), unit: 'ppm', width: fieldWidth),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _vitalField(
    String label,
    String? value,
    ValueChanged<String> onChanged, {
    String? unit,
    TextEditingController? controller,
    double width = 180,
  }) {
    final displayLabel = unit != null && unit.isNotEmpty ? '$label ($unit)' : label;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(displayLabel),
          TextFormField(
            controller: controller,
            initialValue: controller == null ? value : null,
            onChanged: onChanged,
            decoration: InputDecoration(
              suffixText: unit,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosisSection() {
    return _buildSection(
      title: 'Diagnóstico y tratamiento',
      children: [
        _buildLabel('Alergia'),
        TextFormField(
          initialValue: _form.allergy,
          onChanged: (v) => _form = _form.copyWith(allergy: v),
        ),
        const SizedBox(height: 12),
        _buildLabel('Diagnóstico', required: true),
        TextFormField(
          initialValue: _form.diagnostic,
          maxLines: 2,
          onChanged: (v) => _form = _form.copyWith(diagnostic: v),
          validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
        ),
        const SizedBox(height: 12),
        _buildLabel('Dieta'),
        TextFormField(
          initialValue: _form.diet,
          maxLines: 2,
          onChanged: (v) => _form = _form.copyWith(diet: v),
        ),
      ],
    );
  }

  Widget _buildMedicamentsSection() {
    return _buildSection(
      title: 'Órdenes de medicamentos',
      children: [
        MedicamentSelector(onSelected: _addMedicament),
        const SizedBox(height: 16),
        ...(_form.medicaments ?? []).asMap().entries.map((entry) {
          final i = entry.key;
          final med = entry.value;
          return Container(
            padding: const EdgeInsets.only(bottom: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${med.activeIngredient} ${med.type} ${med.concentration}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          SizedBox(
                            width: 120,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Marca', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                                TextFormField(
                                  initialValue: med.recommendedBrand,
                                  onChanged: (v) {
                                    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                                    meds[i] = meds[i].copyWith(recommendedBrand: v);
                                    setState(() => _form = _form.copyWith(medicaments: meds));
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 100,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                 const Text('Cantidad *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                                TextFormField(
                                  initialValue: med.medicamentQuantity?.toString() ?? '',
                                  keyboardType: TextInputType.number,
                                  onChanged: (v) {
                                    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                                    meds[i] = meds[i].copyWith(medicamentQuantity: int.tryParse(v));
                                    setState(() => _form = _form.copyWith(medicaments: meds));
                                  },
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) return 'Requerido';
                                    final n = int.tryParse(v.trim());
                                    if (n == null || n < 0) return 'Inválido';
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 100,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Dosificación *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                                TextFormField(
                                  initialValue: med.dosage,
                                  onChanged: (v) {
                                    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                                    meds[i] = meds[i].copyWith(dosage: v);
                                    setState(() => _form = _form.copyWith(medicaments: meds));
                                  },
                                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Frecuencia *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                                TextFormField(
                                  initialValue: med.frequency,
                                  onChanged: (v) {
                                    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                                    meds[i] = meds[i].copyWith(frequency: v);
                                    setState(() => _form = _form.copyWith(medicaments: meds));
                                  },
                                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 100,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Duración *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                                TextFormField(
                                  initialValue: med.duration,
                                  onChanged: (v) {
                                    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                                    meds[i] = meds[i].copyWith(duration: v);
                                    setState(() => _form = _form.copyWith(medicaments: meds));
                                  },
                                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: AppTheme.brandError),
                  onPressed: () => _removeMedicament(i),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 24),
        SizedBox(
          height: 42,
          child: ElevatedButton(
            onPressed: _loading ? null : _handleSubmit,
            child: Text(_loading ? 'Guardando...' : 'Guardar receta'),
          ),
        ),
      ],
    );
  }
}

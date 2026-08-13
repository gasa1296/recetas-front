import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/medicament.dart';
import '../../models/prescription_template.dart';
import '../../models/room.dart';
import '../../services/room_service.dart';
import '../../providers/templates_provider.dart';
import '../../widgets/medicament_selector.dart';

class TemplatesFormScreen extends StatefulWidget {
  final int? id;

  const TemplatesFormScreen({super.key, this.id});

  @override
  State<TemplatesFormScreen> createState() => _TemplatesFormScreenState();
}

class _TemplatesFormScreenState extends State<TemplatesFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late PrescriptionTemplate _form;
  List<Room> _rooms = [];
  bool _loading = false;
  bool _initialized = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _form = PrescriptionTemplate(
      name: '',
      medicaments: [],
    );
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final roomService = RoomService();
      _rooms = await roomService.list();

      if (widget.id != null && mounted) {
        _form = await context.read<TemplatesProvider>().loadTemplate(widget.id!);
      }
      setState(() => _initialized = true);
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

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      await context.read<TemplatesProvider>().saveTemplate(widget.id, _form);
      if (mounted) context.go('/templates');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.all(16),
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
                      _buildTemplateSection(),
                      const SizedBox(height: 20),
                      _buildMedicamentsSection(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PLANTILLAS',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandSecondary, letterSpacing: 1.5),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.id != null ? 'Editar plantilla' : 'Crear plantilla',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Reutiliza datos clínicos y medicamentos en nuevas recetas.',
                  style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => context.go('/templates'),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFF1F5F9),
              foregroundColor: AppTheme.brandPrimary,
              side: const BorderSide(color: AppTheme.brandBorder),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Volver a la lista'),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.brandError.withValues(alpha: 0.06),
        border: Border.all(color: AppTheme.brandError.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(_error, style: const TextStyle(color: AppTheme.brandError, fontSize: 13)),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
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
              Container(width: 4, height: 20, decoration: BoxDecoration(
                color: AppTheme.brandPrimary,
                borderRadius: BorderRadius.circular(2),
              )),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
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

  Widget _buildTemplateSection() {
    return _buildSection(
      title: 'Datos de la plantilla',
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Nombre', required: true),
                  TextFormField(
                    initialValue: _form.name,
                    onChanged: (v) => setState(() => _form = _form.copyWith(name: v)),
                    validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Consultorio'),
                  DropdownButtonFormField<int>(
                    initialValue: _form.roomId,
                    items: _rooms.map((r) {
                      return DropdownMenuItem(value: r.id, child: Text(r.name));
                    }).toList(),
                    onChanged: (v) => setState(() => _form = _form.copyWith(roomId: v)),
                    decoration: const InputDecoration(hintText: 'Seleccionar consultorio'),
                  ),
                ],
              ),
            ),
          ],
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
                        '${med.activeIngredient} ${med.concentration}',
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
                                const Text('Cantidad', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                                TextFormField(
                                  initialValue: med.medicamentQuantity?.toString() ?? '',
                                  onChanged: (v) {
                                    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                                    meds[i] = meds[i].copyWith(medicamentQuantity: int.tryParse(v));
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
                                const Text('Dosificación', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                                TextFormField(
                                  initialValue: med.dosage,
                                  onChanged: (v) {
                                    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                                    meds[i] = meds[i].copyWith(dosage: v);
                                    setState(() => _form = _form.copyWith(medicaments: meds));
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Frecuencia', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                                TextFormField(
                                  initialValue: med.frequency,
                                  onChanged: (v) {
                                    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                                    meds[i] = meds[i].copyWith(frequency: v);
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
                                const Text('Duración', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
                                TextFormField(
                                  initialValue: med.duration,
                                  onChanged: (v) {
                                    final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                                    meds[i] = meds[i].copyWith(duration: v);
                                    setState(() => _form = _form.copyWith(medicaments: meds));
                                  },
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
            child: Text(_loading ? 'Guardando...' : 'Guardar plantilla'),
          ),
        ),
      ],
    );
  }
}

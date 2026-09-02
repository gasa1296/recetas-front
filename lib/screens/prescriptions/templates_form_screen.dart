import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/medicament.dart';
import '../../models/prescription_template.dart';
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
  PrescriptionTemplate _form = PrescriptionTemplate(name: '', medicaments: []);
  bool _loading = false;
  bool _initialized = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      if (widget.id != null && mounted) {
        final template = await context.read<TemplatesProvider>().loadTemplate(widget.id!);
        _form = template;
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
      if (mounted && context.mounted) context.go('/templates');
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
                      _buildDataSection(),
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
                  'INTERFAZ CLÍNICA',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandSecondary, letterSpacing: 1.5),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.id != null ? 'Editar plantilla' : 'Crear plantilla',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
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

  Widget _buildDataSection() {
    return _buildSection(
      title: 'Datos de la plantilla',
      children: [
        SizedBox(
          width: 400,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Nombre', required: true),
              TextFormField(
                initialValue: _form.name,
                onChanged: (v) => _form = _form.copyWith(name: v),
                validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _medField(String label, String? value, ValueChanged<String> onChanged, {double width = 100}) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
          TextFormField(
            initialValue: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildMedicamentsSection() {
    return _buildSection(
      title: 'Medicamentos',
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
                          _medField('Marca', med.recommendedBrand, (v) {
                            final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            meds[i] = meds[i].copyWith(recommendedBrand: v);
                            setState(() => _form = _form.copyWith(medicaments: meds));
                          }, width: 120),
                          _medField('Cantidad', med.medicamentQuantity?.toString(), (v) {
                            final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            meds[i] = meds[i].copyWith(medicamentQuantity: int.tryParse(v));
                            setState(() => _form = _form.copyWith(medicaments: meds));
                          }),
                          _medField('Dosificación', med.dosage, (v) {
                            final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            meds[i] = meds[i].copyWith(dosage: v);
                            setState(() => _form = _form.copyWith(medicaments: meds));
                          }),
                          _medField('Frecuencia', med.frequency, (v) {
                            final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            meds[i] = meds[i].copyWith(frequency: v);
                            setState(() => _form = _form.copyWith(medicaments: meds));
                          }, width: 110),
                          _medField('Duración', med.duration, (v) {
                            final meds = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            meds[i] = meds[i].copyWith(duration: v);
                            setState(() => _form = _form.copyWith(medicaments: meds));
                          }),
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

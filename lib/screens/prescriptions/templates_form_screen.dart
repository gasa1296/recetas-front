import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/medicament.dart';
import '../../models/prescription_template.dart';
import '../../providers/templates_provider.dart';
import '../../widgets/medicament_selector.dart';
import '../../widgets/api_error_banner.dart';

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

    if ((_form.medicaments ?? []).isEmpty) {
      setState(() => _error = 'Debes agregar al menos un medicamento a la plantilla.');
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      await context.read<TemplatesProvider>().saveTemplate(widget.id, _form);
      if (mounted && context.mounted) context.go('/templates');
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

    final isEditing = widget.id != null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isEditing),
          const SizedBox(height: 24),
          if (_error.isNotEmpty) _buildError(),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDataSection(),
                const SizedBox(height: 24),
                _buildMedicamentsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isEditing) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;
        final titleContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ESQUEMAS CLÍNICOS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.brandSecondary,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isEditing ? 'Editar Plantilla de Receta' : 'Nueva Plantilla de Receta',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
            ),
            const SizedBox(height: 4),
            const Text(
              'Configura los fármacos, dosis, frecuencias y sugerencias comerciales habituales.',
              style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
            ),
          ],
        );

        final backButton = OutlinedButton.icon(
          onPressed: () => context.go('/templates'),
          icon: const Icon(Icons.arrow_back, size: 16),
          label: const Text('Volver a la lista'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.brandPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );

        return Container(
          padding: EdgeInsets.all(isCompact ? 16 : 24),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleContent,
                    const SizedBox(height: 14),
                    backButton,
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: titleContent),
                    const SizedBox(width: 16),
                    backButton,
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

  Widget _buildDataSection() {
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
          const Row(
            children: [
              Icon(Icons.bookmark_outline, color: AppTheme.brandAccent, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Identificación del Esquema / Plantilla',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nombre de la Plantilla *',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  initialValue: _form.name,
                  decoration: const InputDecoration(
                    hintText: 'Ej. Tratamiento Infección Respiratoria Alta, HTA Leve, etc.',
                  ),
                  onChanged: (v) => _form = _form.copyWith(name: v),
                  validator: (v) => v == null || v.trim().isEmpty ? 'El nombre de la plantilla es obligatorio' : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _medField(String label, String? value, ValueChanged<String> onChanged, {double? width}) {
    return SizedBox(
      width: width ?? 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandTextSecondary)),
          const SizedBox(height: 4),
          TextFormField(
            initialValue: value,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildMedicamentsSection() {
    final meds = _form.medicaments ?? [];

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
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              const Icon(Icons.medication_outlined, color: AppTheme.brandAccent, size: 20),
              const Text(
                'Fármacos del Esquema',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.brandAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${meds.length} agregados',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          MedicamentSelector(onSelected: _addMedicament),
          const SizedBox(height: 20),

          if (meds.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Column(
                children: [
                  Icon(Icons.search, size: 28, color: AppTheme.brandSecondary),
                  SizedBox(height: 8),
                  Text(
                    'Usa el buscador superior para agregar principios activos a esta plantilla.',
                    style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
                  ),
                ],
              ),
            )
          else
            Column(
              children: List.generate(meds.length, (i) {
                final med = meds[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.brandBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.15),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(
                                  '${med.activeIngredient} ${med.concentration}',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                                ),
                                if (med.type.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      med.type,
                                      style: const TextStyle(fontSize: 10, color: AppTheme.brandSecondary),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.brandError),
                            tooltip: 'Quitar fármaco',
                            onPressed: () => _removeMedicament(i),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          _medField('Marca Sugerida', med.recommendedBrand, (v) {
                            final updated = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            updated[i] = updated[i].copyWith(recommendedBrand: v);
                            setState(() => _form = _form.copyWith(medicaments: updated));
                          }, width: 160),
                          _medField('Cantidad', med.medicamentQuantity?.toString(), (v) {
                            final updated = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            updated[i] = updated[i].copyWith(medicamentQuantity: int.tryParse(v));
                            setState(() => _form = _form.copyWith(medicaments: updated));
                          }, width: 100),
                          _medField('Dosificación', med.dosage, (v) {
                            final updated = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            updated[i] = updated[i].copyWith(dosage: v);
                            setState(() => _form = _form.copyWith(medicaments: updated));
                          }, width: 140),
                          _medField('Frecuencia', med.frequency, (v) {
                            final updated = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            updated[i] = updated[i].copyWith(frequency: v);
                            setState(() => _form = _form.copyWith(medicaments: updated));
                          }, width: 140),
                          _medField('Duración', med.duration, (v) {
                            final updated = List<PrescriptionMedicament>.from(_form.medicaments ?? []);
                            updated[i] = updated[i].copyWith(duration: v);
                            setState(() => _form = _form.copyWith(medicaments: updated));
                          }, width: 130),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ),

          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 20),

          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: () => context.go('/templates'),
                child: const Text('Cancelar'),
              ),
              ElevatedButton.icon(
                onPressed: _loading ? null : _handleSubmit,
                icon: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: Text(_loading ? 'Guardando...' : 'Guardar Plantilla'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.brandAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

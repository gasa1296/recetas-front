import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/medicament.dart';

class MedicamentOrderRow extends StatefulWidget {
  final int index;
  final PrescriptionMedicament med;
  final ValueChanged<PrescriptionMedicament> onChanged;
  final VoidCallback onRemove;

  const MedicamentOrderRow({
    super.key,
    required this.index,
    required this.med,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<MedicamentOrderRow> createState() => _MedicamentOrderRowState();
}

class _MedicamentOrderRowState extends State<MedicamentOrderRow> {
  late final TextEditingController _brandController;
  late final TextEditingController _quantityController;
  late final TextEditingController _dosageController;
  late final TextEditingController _frequencyController;
  late final TextEditingController _durationController;

  @override
  void initState() {
    super.initState();
    _brandController =
        TextEditingController(text: widget.med.recommendedBrand ?? '');
    _quantityController = TextEditingController(
        text: widget.med.medicamentQuantity?.toString() ?? '');
    _dosageController = TextEditingController(text: widget.med.dosage);
    _frequencyController = TextEditingController(text: widget.med.frequency);
    _durationController = TextEditingController(text: widget.med.duration);
  }

  @override
  void didUpdateWidget(MedicamentOrderRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.med != oldWidget.med) {
      if (_brandController.text != (widget.med.recommendedBrand ?? '')) {
        _brandController.text = widget.med.recommendedBrand ?? '';
      }
      final qtyStr = widget.med.medicamentQuantity?.toString() ?? '';
      if (_quantityController.text != qtyStr) {
        _quantityController.text = qtyStr;
      }
      if (_dosageController.text != widget.med.dosage) {
        _dosageController.text = widget.med.dosage;
      }
      if (_frequencyController.text != widget.med.frequency) {
        _frequencyController.text = widget.med.frequency;
      }
      if (_durationController.text != widget.med.duration) {
        _durationController.text = widget.med.duration;
      }
    }
  }

  @override
  void dispose() {
    _brandController.dispose();
    _quantityController.dispose();
    _dosageController.dispose();
    _frequencyController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _emitChange() {
    final qty = int.tryParse(_quantityController.text.trim());
    final brand = _brandController.text.trim();
    final updated = widget.med.copyWith(
      recommendedBrand: brand.isEmpty ? null : brand,
      medicamentQuantity: qty,
      dosage: _dosageController.text.trim(),
      frequency: _frequencyController.text.trim(),
      duration: _durationController.text.trim(),
    );
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final isControlled = widget.med.isControlledSubstance ||
        widget.med.group.toLowerCase().contains('ansiolitico');

    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${widget.med.activeIngredient} ${widget.med.type} ${widget.med.concentration}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.brandPrimary,
                      ),
                    ),
                    if (isControlled)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFF59E0B)),
                        ),
                        child: const Text(
                          'Sustancia Controlada',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                  ],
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
                          const Text('Marca',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF6B7280))),
                          TextFormField(
                            controller: _brandController,
                            onChanged: (_) => _emitChange(),
                            onSaved: (_) => _emitChange(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Cantidad *',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF6B7280))),
                          TextFormField(
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _emitChange(),
                            onSaved: (_) => _emitChange(),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Requerido';
                              }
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
                          const Text('Dosificación *',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF6B7280))),
                          TextFormField(
                            controller: _dosageController,
                            onChanged: (_) => _emitChange(),
                            onSaved: (_) => _emitChange(),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Requerido'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 110,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Frecuencia *',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF6B7280))),
                          TextFormField(
                            controller: _frequencyController,
                            onChanged: (_) => _emitChange(),
                            onSaved: (_) => _emitChange(),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Requerido'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Duración *',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF6B7280))),
                          TextFormField(
                            controller: _durationController,
                            onChanged: (_) => _emitChange(),
                            onSaved: (_) => _emitChange(),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Requerido'
                                : null,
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
            onPressed: widget.onRemove,
          ),
        ],
      ),
    );
  }
}

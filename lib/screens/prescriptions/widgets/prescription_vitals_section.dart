import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/prescription.dart';
import 'prescription_form_section_card.dart';

class PrescriptionVitalsSection extends StatelessWidget {
  final Prescription form;
  final TextEditingController systolicController;
  final TextEditingController diastolicController;
  final ValueChanged<Prescription> onFormChanged;
  final VoidCallback onPressureChanged;

  const PrescriptionVitalsSection({
    super.key,
    required this.form,
    required this.systolicController,
    required this.diastolicController,
    required this.onFormChanged,
    required this.onPressureChanged,
  });

  Widget _vitalField(
    BuildContext context,
    String label,
    String? value,
    ValueChanged<String> onChanged, {
    String? unit,
    TextEditingController? controller,
    double width = 180,
  }) {
    final palette = context.palette;
    final displayLabel = unit != null && unit.isNotEmpty ? '$label ($unit)' : label;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              displayLabel,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: palette.textPrimary),
            ),
          ),
          TextFormField(
            controller: controller,
            initialValue: controller == null ? value : null,
            onChanged: onChanged,
            onSaved: (v) => onChanged(v ?? ''),
            decoration: InputDecoration(
              suffixText: unit,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fieldWidth = constraints.maxWidth < 400
            ? (constraints.maxWidth - 20).clamp(140.0, 180.0)
            : 180.0;

        return PrescriptionFormSectionCard(
          title: 'Signos vitales',
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _vitalField(context, 'Temperatura', form.temp, (v) => onFormChanged(form.copyWith(temp: v)), unit: '°C', width: fieldWidth),
                _vitalField(context, 'Peso', form.weight, (v) => onFormChanged(form.copyWith(weight: v)), unit: 'kg', width: fieldWidth),
                _vitalField(context, 'Altura', form.height, (v) => onFormChanged(form.copyWith(height: v)), unit: 'cm', width: fieldWidth),
                _vitalField(context, 'Presión sistólica', null, (_) => onPressureChanged(), controller: systolicController, unit: 'mmHg', width: fieldWidth),
                _vitalField(context, 'Presión diastólica', null, (_) => onPressureChanged(), controller: diastolicController, unit: 'mmHg', width: fieldWidth),
                _vitalField(context, 'Saturación', form.saturation, (v) => onFormChanged(form.copyWith(saturation: v)), unit: '%', width: fieldWidth),
                _vitalField(context, 'PPM', form.ppm, (v) => onFormChanged(form.copyWith(ppm: v)), unit: 'ppm', width: fieldWidth),
              ],
            ),
          ],
        );
      },
    );
  }
}

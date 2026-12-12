import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/prescription.dart';
import '../../../models/room.dart';
import 'prescription_form_section_card.dart';

class PrescriptionClinicalDetailsSection extends StatelessWidget {
  final Prescription form;
  final List<Room> rooms;
  final ValueChanged<Prescription> onFormChanged;
  final VoidCallback onAllergyChanged;

  const PrescriptionClinicalDetailsSection({
    super.key,
    required this.form,
    required this.rooms,
    required this.onFormChanged,
    required this.onAllergyChanged,
  });

  Widget _buildLabel(BuildContext context, String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        required ? '$label *' : label,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: context.palette.textPrimary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return PrescriptionFormSectionCard(
              title: 'Contexto clínico',
              children: [
                SizedBox(
                  width: constraints.maxWidth < 320 ? double.infinity : 300,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel(context, 'Consultorio', required: true),
                      DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: form.roomId,
                        items: rooms.map((r) {
                          return DropdownMenuItem(
                            value: r.id,
                            child: Text(r.name, overflow: TextOverflow.ellipsis),
                          );
                        }).toList(),
                        onChanged: (v) => onFormChanged(form.copyWith(roomId: v)),
                        validator: (v) => v == null ? 'Requerido' : null,
                        decoration: const InputDecoration(hintText: 'Seleccionar consultorio'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class PrescriptionDiagnosisSection extends StatelessWidget {
  final Prescription form;
  final ValueChanged<Prescription> onFormChanged;
  final VoidCallback onAllergyChanged;

  const PrescriptionDiagnosisSection({
    super.key,
    required this.form,
    required this.onFormChanged,
    required this.onAllergyChanged,
  });

  Widget _buildLabel(BuildContext context, String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        required ? '$label *' : label,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: context.palette.textPrimary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PrescriptionFormSectionCard(
      title: 'Diagnóstico y tratamiento',
      children: [
        _buildLabel(context, 'Alergia'),
        TextFormField(
          initialValue: form.allergy,
          onChanged: (v) {
            onFormChanged(form.copyWith(allergy: v));
            onAllergyChanged();
          },
          onSaved: (v) => onFormChanged(form.copyWith(allergy: v ?? '')),
        ),
        const SizedBox(height: 12),
        _buildLabel(context, 'Diagnóstico', required: true),
        TextFormField(
          initialValue: form.diagnostic,
          maxLines: 2,
          onChanged: (v) => onFormChanged(form.copyWith(diagnostic: v)),
          onSaved: (v) => onFormChanged(form.copyWith(diagnostic: v ?? '')),
          validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
        ),
        const SizedBox(height: 12),
        _buildLabel(context, 'Dieta'),
        TextFormField(
          initialValue: form.diet,
          maxLines: 2,
          onChanged: (v) => onFormChanged(form.copyWith(diet: v)),
          onSaved: (v) => onFormChanged(form.copyWith(diet: v ?? '')),
        ),
      ],
    );
  }
}

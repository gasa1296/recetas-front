import 'package:flutter/material.dart';
import '../../../models/clinical_record.dart';
import '../../../models/medicament.dart';
import '../../../models/prescription.dart';
import '../../../widgets/medicament_selector.dart';
import 'clinical_alerts_banner.dart';
import 'medicament_order_row.dart';
import 'prescription_form_section_card.dart';

class PrescriptionMedicamentsSection extends StatelessWidget {
  final Prescription form;
  final List<ClinicalAlert> clinicalAlerts;
  final bool loading;
  final ValueChanged<Medicament> onAddMedicament;
  final void Function(int index, PrescriptionMedicament updated) onUpdateMedicament;
  final ValueChanged<int> onRemoveMedicament;
  final VoidCallback onSubmit;

  const PrescriptionMedicamentsSection({
    super.key,
    required this.form,
    required this.clinicalAlerts,
    required this.loading,
    required this.onAddMedicament,
    required this.onUpdateMedicament,
    required this.onRemoveMedicament,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final meds = form.medicaments ?? [];

    return PrescriptionFormSectionCard(
      title: 'Órdenes de medicamentos',
      children: [
        if (clinicalAlerts.isNotEmpty) ...[
          ClinicalAlertsBanner(alerts: clinicalAlerts),
          const SizedBox(height: 12),
        ],
        MedicamentSelector(onSelected: onAddMedicament),
        const SizedBox(height: 16),
        ...meds.asMap().entries.map((entry) {
          final i = entry.key;
          final med = entry.value;
          return MedicamentOrderRow(
            key: ValueKey('med_${med.id}_$i'),
            index: i,
            med: med,
            onChanged: (updated) => onUpdateMedicament(i, updated),
            onRemove: () => onRemoveMedicament(i),
          );
        }),
        const SizedBox(height: 24),
        SizedBox(
          height: 42,
          child: ElevatedButton(
            onPressed: loading ? null : onSubmit,
            child: Text(loading ? 'Guardando...' : 'Guardar receta'),
          ),
        ),
      ],
    );
  }
}

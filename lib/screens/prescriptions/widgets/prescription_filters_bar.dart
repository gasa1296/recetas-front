import 'package:flutter/material.dart';
import '../../../config/theme.dart';

class PrescriptionFiltersBar extends StatelessWidget {
  final int? selectedStatusFilter;
  final int totalCount;
  final int filteredCount;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<int?> onStatusSelected;

  const PrescriptionFiltersBar({
    super.key,
    required this.selectedStatusFilter,
    required this.totalCount,
    required this.filteredCount,
    required this.onSearchChanged,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar por paciente, cédula o diagnóstico...',
                    prefixIcon: Icon(Icons.search, size: 20, color: palette.textSecondary),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  onChanged: onSearchChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text('Todas (${selectedStatusFilter == null ? totalCount : filteredCount})'),
                  selected: selectedStatusFilter == null,
                  onSelected: (_) => onStatusSelected(null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Activas / Emitidas'),
                  selected: selectedStatusFilter == 1,
                  onSelected: (_) => onStatusSelected(1),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Borradores'),
                  selected: selectedStatusFilter == 0,
                  onSelected: (_) => onStatusSelected(0),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

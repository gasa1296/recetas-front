import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/prescriptions_provider.dart';
import '../../models/prescription.dart';

class PrescriptionsIndexScreen extends StatefulWidget {
  const PrescriptionsIndexScreen({super.key});

  @override
  State<PrescriptionsIndexScreen> createState() => _PrescriptionsIndexScreenState();
}

class _PrescriptionsIndexScreenState extends State<PrescriptionsIndexScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PrescriptionsProvider>().fetchPrescriptions();
    });
  }

  Future<void> _deletePrescription(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar esta receta?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: AppTheme.brandError)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<PrescriptionsProvider>().removePrescription(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PrescriptionsProvider>();
    final items = provider.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recetas médicas',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
            ),
            ElevatedButton(
              onPressed: () => context.go('/prescriptions/create'),
              child: const Text('Crear receta'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (provider.loading)
              const Center(child: Padding(
                padding: EdgeInsets.all(48),
                child: CircularProgressIndicator(),
              ))
            else if (items.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: Text('No se encontraron recetas.', style: TextStyle(color: AppTheme.brandTextSecondary)),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.brandSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.brandBorder),
                    ),
                    child: _buildDataTable(items),
                  ),
              ),
          ]
        ),
        if (!provider.loading && items.isNotEmpty) _buildPagination(provider),
      ],
    );
  }

  Widget _buildPagination(PrescriptionsProvider provider) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Página ${provider.currentPage} de ${provider.lastPage} · ${provider.total} receta(s)',
            style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
          ),
          Row(
            children: [
              TextButton(
                onPressed: provider.hasPreviousPage ? () => provider.previousPage() : null,
                child: const Text('Anterior'),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: provider.hasNextPage ? () => provider.nextPage() : null,
                child: const Text('Siguiente'),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildDataTable(List<Prescription> items) {
    return DataTable(
      columnSpacing: 24,
      columns: const [
        DataColumn(label: Text('Paciente', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF6B7280)))),
        DataColumn(label: Text('Cedula', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF6B7280)))),
        DataColumn(label: Text('Consultorio', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF6B7280)))),
        DataColumn(label: Text('Estado', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF6B7280)))),
        DataColumn(label: SizedBox.shrink()),
      ],
      rows: items.map((p) {
        final prescriptionId = p.id;
        Widget? rowOptions;
        if (prescriptionId != null) {
          rowOptions = _buildRowOptions(prescriptionId, p.status);
        }
        return DataRow(cells: [
          DataCell(Text(
            '${p.patient?.firstName ?? ''} ${p.patient?.lastName ?? ''}',
            style: const TextStyle(color: Color(0xFF111827)),
          )),
          DataCell(Text(
            p.patient?.identification ?? '',
            style: const TextStyle(color: AppTheme.brandTextSecondary),
          )),
          DataCell(Text(
            p.room?.name ?? '',
            style: const TextStyle(color: AppTheme.brandTextSecondary),
          )),
          DataCell(_buildStatusBadge(p.status, p.prettyStatus)),
          DataCell(rowOptions ?? const SizedBox.shrink()),
        ]);
      }).toList(),
    );
  }

  Widget _buildStatusBadge(int? status, String? prettyStatus) {
    final isActive = status == 1;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.brandSuccess.withValues(alpha: 0.1)
            : AppTheme.brandWarning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        prettyStatus ?? (isActive ? 'Activo' : 'Borrador'),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isActive ? const Color(0xFF166534) : const Color(0xFF854D0E),
        ),
      ),
    );
  }
  
  Widget _buildRowOptions(int id, int? status) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
          TextButton(
            onPressed: () => context.go('/prescriptions/$id'),
            child: const Text('Detalles'),
          ),
          if (status == 0)
            TextButton(
              onPressed: () => context.go('/prescriptions/$id/edit'),
              child: const Text('Editar'),
            ),
          TextButton(
            onPressed: () => _deletePrescription(id),
            child: const Text('Eliminar', style: TextStyle(color: AppTheme.brandError)),
          ),
      ],
    );
  }
}

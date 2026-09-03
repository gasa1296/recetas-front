import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/prescription.dart';
import '../../providers/prescriptions_provider.dart';

class PrescriptionsIndexScreen extends StatefulWidget {
  const PrescriptionsIndexScreen({super.key});

  @override
  State<PrescriptionsIndexScreen> createState() => _PrescriptionsIndexScreenState();
}

class _PrescriptionsIndexScreenState extends State<PrescriptionsIndexScreen> {
  String _searchQuery = '';
  int? _selectedStatusFilter; // null = Todas, 1 = Activas, 0 = Borradores, 2/3 = Dispensadas

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PrescriptionsProvider>().fetchPrescriptions();
    });
  }

  Future<void> _deletePrescription(Prescription p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.brandError, size: 24),
            SizedBox(width: 8),
            Text('Eliminar Receta'),
          ],
        ),
        content: Text(
          '¿Estás seguro de que deseas eliminar permanentemente la receta #${p.id} emitida a "${p.patient?.firstName ?? ''} ${p.patient?.lastName ?? ''}"?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandError,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<PrescriptionsProvider>().removePrescription(p.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Receta #${p.id} eliminada correctamente.')),
        );
      }
    }
  }

  List<Prescription> _filterItems(List<Prescription> items) {
    return items.where((p) {
      if (_selectedStatusFilter != null && p.status != _selectedStatusFilter) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final patientName = '${p.patient?.firstName ?? ''} ${p.patient?.lastName ?? ''}'.toLowerCase();
        final patientId = (p.patient?.identification ?? '').toLowerCase();
        final roomName = (p.room?.name ?? '').toLowerCase();
        final diag = (p.diagnostic ?? '').toLowerCase();
        if (!patientName.contains(query) && !patientId.contains(query) && !roomName.contains(query) && !diag.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PrescriptionsProvider>();
    final allItems = provider.items;
    final filteredItems = _filterItems(allItems);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(provider.total),
        const SizedBox(height: 20),

        // Barra de búsqueda y filtros
        _buildFilterBar(allItems),
        const SizedBox(height: 20),

        if (provider.loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (allItems.isEmpty)
          _buildEmptyState('No se encontraron recetas emitidas', 'Crea una nueva prescripción para comenzar el historial médico.')
        else if (filteredItems.isEmpty)
          _buildEmptyState('No hay recetas que coincidan con la búsqueda', 'Intenta ajustar los términos de búsqueda o filtros de estado.')
        else ...[
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.brandSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.brandBorder),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 900),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                    horizontalMargin: 20,
                    columnSpacing: 24,
                    columns: const [
                      DataColumn(label: Text('PACIENTE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandSecondary, letterSpacing: 1))),
                      DataColumn(label: Text('CÉDULA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandSecondary, letterSpacing: 1))),
                      DataColumn(label: Text('CONSULTORIO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandSecondary, letterSpacing: 1))),
                      DataColumn(label: Text('FÁRMACOS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandSecondary, letterSpacing: 1))),
                      DataColumn(label: Text('ESTADO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandSecondary, letterSpacing: 1))),
                      DataColumn(label: Text('ACCIONES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandSecondary, letterSpacing: 1))),
                    ],
                    rows: filteredItems.map((p) => _buildDataRow(p)).toList(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildPagination(provider),
        ],
      ],
    );
  }

  Widget _buildHeader(int totalCount) {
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
                Row(
                  children: [
                    Text(
                      'RECETARIO CLÍNICO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.brandSecondary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.brandAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$totalCount prescripción(es)',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Recetas Médicas',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Historial de récipes prescritos, firmados electrónicamente con certificado X.509 y código QR.',
                  style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () => context.go('/prescriptions/create'),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Nueva Receta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(List<Prescription> allItems) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar por paciente, cédula o diagnóstico...',
                    prefixIcon: Icon(Icons.search, size: 20, color: AppTheme.brandSecondary),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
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
                  label: Text('Todas (${allItems.length})'),
                  selected: _selectedStatusFilter == null,
                  onSelected: (_) => setState(() => _selectedStatusFilter = null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Activas / Emitidas'),
                  selected: _selectedStatusFilter == 1,
                  onSelected: (_) => setState(() => _selectedStatusFilter = 1),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Borradores'),
                  selected: _selectedStatusFilter == 0,
                  onSelected: (_) => setState(() => _selectedStatusFilter = 0),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildDataRow(Prescription p) {
    final patientName = '${p.patient?.firstName ?? ''} ${p.patient?.lastName ?? ''}'.trim();
    final patientInitial = patientName.isNotEmpty ? patientName[0].toUpperCase() : 'P';
    final medsCount = p.medicaments?.length ?? 0;

    return DataRow(
      cells: [
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.12),
                child: Text(
                  patientInitial,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    patientName.isNotEmpty ? patientName : 'Sin paciente',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.brandPrimary),
                  ),
                  if (p.diagnostic != null && p.diagnostic!.isNotEmpty)
                    Text(
                      p.diagnostic!,
                      style: const TextStyle(fontSize: 11, color: AppTheme.brandSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ],
          ),
        ),
        DataCell(
          Text(
            p.patient?.identification ?? 'S/I',
            style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w500),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              p.room?.name ?? 'Sin consultorio',
              style: const TextStyle(fontSize: 11, color: AppTheme.brandPrimary, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        DataCell(
          Row(
            children: [
              const Icon(Icons.medication_outlined, size: 16, color: AppTheme.brandAccent),
              const SizedBox(width: 4),
              Text(
                '$medsCount fármaco(s)',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
              ),
            ],
          ),
        ),
        DataCell(_buildStatusBadge(p)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.visibility_outlined, size: 18, color: AppTheme.brandAccent),
                tooltip: 'Ver receta y PDF',
                onPressed: () => context.go('/prescriptions/${p.id}'),
              ),
              if (p.isDraft)
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.brandPrimary),
                  tooltip: 'Editar borrador',
                  onPressed: () => context.go('/prescriptions/${p.id}/edit'),
                ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.brandError),
                tooltip: 'Eliminar receta',
                onPressed: () => _deletePrescription(p),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(Prescription p) {
    Color bg;
    Color text;
    String label;

    if (p.isActive) {
      bg = const Color(0xFFDCFCE7);
      text = const Color(0xFF166534);
      label = 'Activa';
    } else if (p.isDraft) {
      bg = const Color(0xFFFEF3C7);
      text = const Color(0xFF92400E);
      label = 'Borrador';
    } else if (p.isFullyDispensed) {
      bg = const Color(0xFFE0E7FF);
      text = const Color(0xFF3730A3);
      label = 'Dispensada';
    } else if (p.isPartiallyDispensed) {
      bg = const Color(0xFFE0F2FE);
      text = const Color(0xFF0369A1);
      label = 'Parcial';
    } else if (p.isNulled) {
      bg = const Color(0xFFF3E8FF);
      text = const Color(0xFF6B21A8);
      label = 'Anulada';
    } else if (p.isExpired) {
      bg = const Color(0xFFFEE2E2);
      text = const Color(0xFF991B1B);
      label = 'Vencida';
    } else {
      bg = const Color(0xFFF1F5F9);
      text = const Color(0xFF475569);
      label = p.prettyStatus ?? 'Desconocido';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: text),
      ),
    );
  }

  Widget _buildPagination(PrescriptionsProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Página ${provider.currentPage} de ${provider.lastPage} · ${provider.total} receta(s) en total',
            style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
          ),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: provider.hasPreviousPage ? () => provider.previousPage() : null,
                icon: const Icon(Icons.chevron_left, size: 18),
                label: const Text('Anterior'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.brandPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: provider.hasNextPage ? () => provider.nextPage() : null,
                icon: const Icon(Icons.chevron_right, size: 18),
                label: const Text('Siguiente'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.brandPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.12),
            child: const Icon(Icons.receipt_long, size: 36, color: AppTheme.brandAccent),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.go('/prescriptions/create'),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Crear Nueva Receta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }
}

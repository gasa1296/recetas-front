import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';
import '../../../models/prescription.dart';
import '../../../providers/prescriptions_provider.dart';
import 'prescription_status_badge.dart';

class PrescriptionDataTable extends StatelessWidget {
  final List<Prescription> items;
  final PrescriptionsProvider provider;
  final ValueChanged<Prescription> onSignAndEmit;
  final ValueChanged<Prescription> onDelete;
  final ValueChanged<Prescription> onResend;
  final ValueChanged<Prescription> onPrint;
  final ValueChanged<Prescription> onNull;

  const PrescriptionDataTable({
    super.key,
    required this.items,
    required this.provider,
    required this.onSignAndEmit,
    required this.onDelete,
    required this.onResend,
    required this.onPrint,
    required this.onNull,
  });

  DataRow _buildDataRow(BuildContext context, Prescription p) {
    final palette = context.palette;
    final patientName = '${p.patient?.firstName ?? ''} ${p.patient?.lastName ?? ''}'.trim();
    final patientInitial = patientName.isNotEmpty ? patientName[0].toUpperCase() : 'P';
    final medsCount = p.medicaments?.length ?? 0;

    return DataRow(
      cells: [
        DataCell(
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              if (p.isDraft) {
                context.go('/prescriptions/${p.id}/edit');
              } else {
                context.go('/prescriptions/${p.id}');
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: palette.accent.withValues(alpha: 0.12),
                    child: Text(
                      patientInitial,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: palette.accent),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        patientName.isNotEmpty ? patientName : 'Sin paciente',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: palette.primary),
                      ),
                      if (p.diagnostic != null && p.diagnostic!.isNotEmpty)
                        SizedBox(
                          width: 180,
                          child: Text(
                            p.diagnostic!,
                            style: TextStyle(fontSize: 11, color: palette.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        DataCell(
          Text(
            p.patient?.identification ?? 'S/I',
            style: TextStyle(fontSize: 12, color: palette.textSecondary, fontWeight: FontWeight.w500),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              p.room?.name ?? 'Sin consultorio',
              style: TextStyle(fontSize: 11, color: palette.primary, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        DataCell(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.createdAtDate != null
                    ? DateFormat('dd/MM/yyyy').format(p.createdAtDate!)
                    : (p.createdAt?.split('T').first ?? '—'),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: palette.primary),
              ),
              if (p.createdAtDate != null)
                Text(
                  DateFormat('hh:mm a').format(p.createdAtDate!),
                  style: TextStyle(fontSize: 10, color: palette.textSecondary),
                ),
            ],
          ),
        ),
        DataCell(
          Row(
            children: [
              Icon(Icons.medication_outlined, size: 16, color: palette.accent),
              const SizedBox(width: 4),
              Text(
                '$medsCount fármaco(s)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: palette.primary),
              ),
            ],
          ),
        ),
        DataCell(
          PrescriptionStatusBadge.fromPrescription(
            p,
            fontSize: 11,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (p.isDraft) ...[
                IconButton(
                  icon: Icon(Icons.edit_outlined, size: 18, color: palette.primary),
                  tooltip: 'Editar borrador',
                  onPressed: () => context.go('/prescriptions/${p.id}/edit'),
                ),
                IconButton(
                  icon: Icon(Icons.draw_outlined, size: 18, color: palette.success),
                  tooltip: 'Firmar y Emitir',
                  onPressed: () => onSignAndEmit(p),
                ),
                IconButton(
                  icon: Icon(Icons.visibility_outlined, size: 18, color: palette.accent),
                  tooltip: 'Ver detalle del borrador',
                  onPressed: () => context.go('/prescriptions/${p.id}'),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 18, color: palette.error),
                  tooltip: 'Eliminar borrador',
                  onPressed: () => onDelete(p),
                ),
              ] else if (p.isActive) ...[
                IconButton(
                  icon: Icon(Icons.visibility_outlined, size: 18, color: palette.accent),
                  tooltip: 'Ver récipe y PDF',
                  onPressed: () => context.go('/prescriptions/${p.id}'),
                ),
                IconButton(
                  icon: Icon(Icons.send_outlined, size: 18, color: palette.accent),
                  tooltip: 'Reenviar al paciente',
                  onPressed: () => onResend(p),
                ),
                IconButton(
                  icon: Icon(Icons.print_outlined, size: 18, color: palette.primary),
                  tooltip: 'Imprimir PDF',
                  onPressed: () => onPrint(p),
                ),
                IconButton(
                  icon: Icon(Icons.cancel_outlined, size: 18, color: palette.warning),
                  tooltip: 'Anular récipe',
                  onPressed: () => onNull(p),
                ),
              ] else ...[
                IconButton(
                  icon: Icon(Icons.visibility_outlined, size: 18, color: palette.accent),
                  tooltip: 'Ver récipe',
                  onPressed: () => context.go('/prescriptions/${p.id}'),
                ),
                IconButton(
                  icon: Icon(Icons.print_outlined, size: 18, color: palette.textSecondary),
                  tooltip: 'Imprimir PDF',
                  onPressed: () => onPrint(p),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPagination(BuildContext context) {
    final palette = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final infoText = Text(
          'Página ${provider.currentPage} de ${provider.lastPage} · ${provider.total} receta(s) en total',
          style: TextStyle(fontSize: 12, color: palette.textSecondary),
        );

        final buttons = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: provider.hasPreviousPage ? () => provider.previousPage() : null,
              icon: const Icon(Icons.chevron_left, size: 18),
              label: const Text('Anterior'),
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: provider.hasNextPage ? () => provider.nextPage() : null,
              icon: const Icon(Icons.chevron_right, size: 18),
              label: const Text('Siguiente'),
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        );

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: palette.border),
          ),
          child: isMobile
              ? Column(
                  children: [
                    infoText,
                    const SizedBox(height: 10),
                    buttons,
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    infoText,
                    buttons,
                  ],
                ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final colStyle = TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: palette.textSecondary, letterSpacing: 1);

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 1050),
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(palette.surfaceMuted),
                  horizontalMargin: 20,
                  columnSpacing: 24,
                  columns: [
                    DataColumn(label: Text('PACIENTE', style: colStyle)),
                    DataColumn(label: Text('CÉDULA', style: colStyle)),
                    DataColumn(label: Text('CONSULTORIO', style: colStyle)),
                    DataColumn(label: Text('FECHA', style: colStyle)),
                    DataColumn(label: Text('FÁRMACOS', style: colStyle)),
                    DataColumn(label: Text('ESTADO', style: colStyle)),
                    DataColumn(label: Text('ACCIONES', style: colStyle)),
                  ],
                  rows: items.map((p) => _buildDataRow(context, p)).toList(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildPagination(context),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';
import '../../../models/appointment.dart';
import '../../../models/appointment_status.dart';

class PrescriptionAppointmentsCard extends StatelessWidget {
  final List<Appointment> appointments;
  final bool loading;
  final VoidCallback onSchedule;
  final Future<void> Function(Appointment, String) onUpdateStatus;

  const PrescriptionAppointmentsCard({
    super.key,
    required this.appointments,
    required this.loading,
    required this.onSchedule,
    required this.onUpdateStatus,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return 'Fecha no definida';
    try {
      return DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy · hh:mm a', 'es')
          .format(date);
    } catch (_) {
      const months = [
        'ene', 'feb', 'mar', 'abr', 'may', 'jun',
        'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year} · '
          '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
  }

  Widget _buildStatusBadge(String status) {
    final appStatus = AppointmentStatus.fromValue(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: appStatus.backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        appStatus.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: appStatus.color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: palette.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    'Citas Programadas y Consultas de Control',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: palette.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${appointments.length} cita(s)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: palette.accent,
                      ),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: onSchedule,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Programar Cita de Control'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (appointments.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: palette.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                children: [
                  Icon(Icons.event_available_outlined, size: 32, color: palette.textSecondary),
                  const SizedBox(height: 8),
                  Text(
                    'No hay citas de control o seguimiento programadas para este paciente.',
                    style: TextStyle(fontSize: 13, color: palette.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: onSchedule,
                    icon: const Icon(Icons.calendar_month, size: 16),
                    label: const Text('Agendar Primera Cita de Control'),
                    style: OutlinedButton.styleFrom(foregroundColor: palette.textPrimary),
                  ),
                ],
              ),
            )
          else
            Column(
              children: appointments.map((app) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: palette.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: palette.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.calendar_today, size: 20, color: palette.accent),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatDate(app.startsAt),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                                _buildStatusBadge(app.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                if (app.room != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.meeting_room_outlined, size: 14, color: palette.textSecondary),
                                      const SizedBox(width: 4),
                                      Text(app.room!.name, style: TextStyle(fontSize: 12, color: palette.textSecondary)),
                                    ],
                                  ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.timer_outlined, size: 14, color: palette.textSecondary),
                                    const SizedBox(width: 4),
                                    Text('${app.durationMinutes} minutos', style: TextStyle(fontSize: 12, color: palette.textSecondary)),
                                  ],
                                ),
                              ],
                            ),
                            if (app.reason != null && app.reason!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Motivo: ${app.reason!}',
                                style: TextStyle(fontSize: 13, color: palette.textPrimary, fontWeight: FontWeight.w500),
                              ),
                            ],
                            if (app.notes != null && app.notes!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Notas: ${app.notes!}',
                                style: TextStyle(fontSize: 12, color: palette.textSecondary, fontStyle: FontStyle.italic),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        tooltip: 'Actualizar estado',
                        icon: Icon(Icons.more_vert, size: 18, color: palette.textSecondary),
                        onSelected: (newStatus) => onUpdateStatus(app, newStatus),
                        itemBuilder: (ctx) => const [
                          PopupMenuItem(value: 'confirmed', child: Text('Confirmar Cita')),
                          PopupMenuItem(value: 'in_waiting_room', child: Text('En Sala de Espera')),
                          PopupMenuItem(value: 'in_consultation', child: Text('En Consulta')),
                          PopupMenuItem(value: 'completed', child: Text('Marcar Completada')),
                          PopupMenuItem(value: 'cancelled', child: Text('Cancelar Cita')),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

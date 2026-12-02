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
                      color: AppTheme.brandPrimary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Text(
                    'Citas Programadas y Consultas de Control',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.brandPrimary,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.brandAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${appointments.length} cita(s)',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.brandAccent,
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
                  backgroundColor: AppTheme.brandAccent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  textStyle: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold),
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
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.event_available_outlined,
                      size: 32, color: AppTheme.brandSecondary),
                  const SizedBox(height: 8),
                  const Text(
                    'No hay citas de control o seguimiento programadas para este paciente.',
                    style: TextStyle(
                        fontSize: 13, color: AppTheme.brandTextSecondary),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: onSchedule,
                    icon: const Icon(Icons.calendar_month, size: 16),
                    label: const Text('Agendar Primera Cita de Control'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.brandPrimary,
                    ),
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
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.brandBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.brandAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.calendar_today,
                            size: 20, color: AppTheme.brandAccent),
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
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.brandPrimary,
                                    ),
                                  ),
                                ),
                                _buildStatusBadge(app.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (app.room != null) ...[
                                  const Icon(Icons.meeting_room_outlined,
                                      size: 14,
                                      color: AppTheme.brandSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    app.room!.name,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.brandTextSecondary),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                const Icon(Icons.timer_outlined,
                                    size: 14, color: AppTheme.brandSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  '${app.durationMinutes} minutos',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.brandTextSecondary),
                                ),
                              ],
                            ),
                            if (app.reason != null &&
                                app.reason!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Motivo: ${app.reason!}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.brandText,
                                    fontWeight: FontWeight.w500),
                              ),
                            ],
                            if (app.notes != null && app.notes!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Notas: ${app.notes!}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.brandSecondary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        tooltip: 'Actualizar estado',
                        icon: const Icon(Icons.more_vert,
                            size: 18, color: AppTheme.brandSecondary),
                        onSelected: (newStatus) =>
                            onUpdateStatus(app, newStatus),
                        itemBuilder: (ctx) => const [
                          PopupMenuItem(
                              value: 'confirmed',
                              child: Text('Confirmar Cita')),
                          PopupMenuItem(
                              value: 'in_waiting_room',
                              child: Text('En Sala de Espera')),
                          PopupMenuItem(
                              value: 'in_consultation',
                              child: Text('En Consulta')),
                          PopupMenuItem(
                              value: 'completed',
                              child: Text('Marcar Completada')),
                          PopupMenuItem(
                              value: 'cancelled', child: Text('Cancelar Cita')),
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

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/appointment.dart';
import '../../providers/appointments_provider.dart';
import '../../widgets/appointment_form_dialog.dart';

class AppointmentsCalendarScreen extends StatefulWidget {
  const AppointmentsCalendarScreen({super.key});

  @override
  State<AppointmentsCalendarScreen> createState() => _AppointmentsCalendarScreenState();
}

class _AppointmentsCalendarScreenState extends State<AppointmentsCalendarScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentsProvider>().fetchAppointmentsForSelectedDate();
    });
  }

  void _changeDate(int daysDelta) {
    final provider = context.read<AppointmentsProvider>();
    final newDate = provider.selectedDate.add(Duration(days: daysDelta));
    provider.setSelectedDate(newDate);
  }

  Future<void> _pickDate() async {
    final provider = context.read<AppointmentsProvider>();
    final picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      provider.setSelectedDate(picked);
    }
  }

  Future<void> _openCreateModal() async {
    final provider = context.read<AppointmentsProvider>();
    final newAppointment = await showDialog<Appointment>(
      context: context,
      builder: (ctx) => AppointmentFormDialog(initialDate: provider.selectedDate),
    );

    if (newAppointment != null && mounted) {
      try {
        await provider.saveAppointment(null, newAppointment);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Cita médica programada con éxito!'),
              backgroundColor: Color(0xFF166534),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al programar cita: $e')),
          );
        }
      }
    }
  }

  Future<void> _openEditModal(Appointment app) async {
    final provider = context.read<AppointmentsProvider>();
    final updatedAppointment = await showDialog<Appointment>(
      context: context,
      builder: (ctx) => AppointmentFormDialog(appointment: app),
    );

    if (updatedAppointment != null && mounted) {
      try {
        await provider.saveAppointment(app.id, updatedAppointment);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cita médica actualizada correctamente.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al actualizar cita: $e')),
          );
        }
      }
    }
  }

  Future<void> _updateStatus(Appointment app, String newStatus) async {
    final provider = context.read<AppointmentsProvider>();
    try {
      await provider.updateStatus(app.id!, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Estado de la cita actualizado a: $newStatus')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cambiar estado: $e')),
        );
      }
    }
  }

  Future<void> _cancelAppointment(Appointment app) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar Cita Médica'),
        content: const Text('¿Está seguro de que desea cancelar esta cita médica? El horario quedará liberado.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.brandError, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, Cancelar Cita'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AppointmentsProvider>().removeAppointment(app.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cita médica cancelada.')),
        );
      }
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'scheduled':
        return const Color(0xFFFEF3C7);
      case 'confirmed':
        return const Color(0xFFE0F2FE);
      case 'in_waiting_room':
        return const Color(0xFFFED7AA);
      case 'in_consultation':
        return const Color(0xFFDCFCE7);
      case 'completed':
        return const Color(0xFFF1F5F9);
      case 'cancelled':
        return const Color(0xFFFEE2E2);
      case 'no_show':
        return const Color(0xFFF3E8FF);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'scheduled':
        return const Color(0xFF92400E);
      case 'confirmed':
        return const Color(0xFF0369A1);
      case 'in_waiting_room':
        return const Color(0xFFC2410C);
      case 'in_consultation':
        return const Color(0xFF166534);
      case 'completed':
        return const Color(0xFF475569);
      case 'cancelled':
        return const Color(0xFF991B1B);
      case 'no_show':
        return const Color(0xFF6B21A8);
      default:
        return const Color(0xFF334155);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentsProvider>();
    final selectedDate = provider.selectedDate;
    final isToday = DateFormat('yyyy-MM-dd').format(selectedDate) == DateFormat('yyyy-MM-dd').format(DateTime.now());

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(provider, isToday),
                const SizedBox(height: 16),
                _buildFilterChips(provider),
                const SizedBox(height: 20),
                if (provider.loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.items.isEmpty)
                  _buildEmptyState()
                else
                  ...provider.items.map((app) => _buildAppointmentCard(app)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatHeaderDate(DateTime date) {
    try {
      return DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy', 'es').format(date);
    } catch (_) {
      const months = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
      const days = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
      final dayName = days[date.weekday - 1];
      final monthName = months[date.month - 1];
      return '$dayName, ${date.day} de $monthName de ${date.year}';
    }
  }

  Widget _buildHeader(AppointmentsProvider provider, bool isToday) {
    final dateFormatted = _formatHeaderDate(provider.selectedDate);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 650;

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AGENDA CLÍNICA',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandSecondary, letterSpacing: 1.5),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Citas y Consultas',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _openCreateModal,
                      icon: const Icon(Icons.add_circle, color: AppTheme.brandPrimary, size: 32),
                      tooltip: 'Programar Cita',
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AGENDA CLÍNICA',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandSecondary, letterSpacing: 1.5),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Citas y Consultas',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: _openCreateModal,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Programar Cita'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.brandPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              // Date navigator row
              if (isMobile) ...[
                Row(
                  children: [
                    IconButton.outlined(
                      onPressed: () => _changeDate(-1),
                      icon: const Icon(Icons.chevron_left, size: 18),
                      tooltip: 'Día anterior',
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 4),
                    if (!isToday)
                      TextButton(
                        onPressed: () => provider.setSelectedDate(DateTime.now()),
                        child: const Text('Hoy', style: TextStyle(fontSize: 12)),
                      ),
                    const SizedBox(width: 4),
                    IconButton.outlined(
                      onPressed: () => _changeDate(1),
                      icon: const Icon(Icons.chevron_right, size: 18),
                      tooltip: 'Día siguiente',
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_month, color: AppTheme.brandAccent, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  dateFormatted.toUpperCase(),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.brandText),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down, color: AppTheme.brandSecondary, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${provider.items.length} cita(s) agendada(s)',
                  style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w500),
                ),
              ] else ...[
                Row(
                  children: [
                    IconButton.outlined(
                      onPressed: () => _changeDate(-1),
                      icon: const Icon(Icons.chevron_left),
                      tooltip: 'Día anterior',
                    ),
                    const SizedBox(width: 8),
                    if (!isToday)
                      TextButton(
                        onPressed: () => provider.setSelectedDate(DateTime.now()),
                        child: const Text('Hoy'),
                      ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      onPressed: () => _changeDate(1),
                      icon: const Icon(Icons.chevron_right),
                      tooltip: 'Día siguiente',
                    ),
                    const SizedBox(width: 16),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month, color: AppTheme.brandAccent, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              dateFormatted.toUpperCase(),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.brandText),
                            ),
                            const Icon(Icons.arrow_drop_down, color: AppTheme.brandSecondary),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${provider.items.length} cita(s) agendada(s)',
                      style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChips(AppointmentsProvider provider) {
    final filters = [
      {'label': 'Todas', 'value': null},
      {'label': 'Programadas', 'value': 'scheduled'},
      {'label': 'En Espera', 'value': 'in_waiting_room'},
      {'label': 'En Consulta', 'value': 'in_consultation'},
      {'label': 'Completadas', 'value': 'completed'},
      {'label': 'Canceladas', 'value': 'cancelled'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = provider.statusFilter == f['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(f['label'] as String),
              selected: isSelected,
              onSelected: (_) => provider.setStatusFilter(f['value']),
              selectedColor: AppTheme.brandAccent.withValues(alpha: 0.15),
              checkmarkColor: AppTheme.brandAccent,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.brandAccent : AppTheme.brandTextSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAppointmentCard(Appointment app) {
    final startTimeStr = app.startsAt != null ? DateFormat('HH:mm').format(app.startsAt!) : '--:--';
    final endTimeStr = app.endsAt != null ? DateFormat('HH:mm').format(app.endsAt!) : '--:--';
    final patientName = app.patient != null ? '${app.patient!.firstName} ${app.patient!.lastName}' : 'Paciente #${app.patientId}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Time badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: AppTheme.brandPrimaryLight),
                    const SizedBox(height: 4),
                    Text(
                      startTimeStr,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.brandPrimary),
                    ),
                    Text(
                      endTimeStr,
                      style: const TextStyle(fontSize: 11, color: AppTheme.brandSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Patient info & Reason
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                patientName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.brandText),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (app.patient?.identification.isNotEmpty == true) ...[
                              const SizedBox(width: 6),
                              Text(
                                '· ${app.patient!.identification}',
                                style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary),
                              ),
                            ],
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _getStatusBgColor(app.status),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            app.prettyStatus,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _getStatusTextColor(app.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (app.room != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.brandSecondary),
                          const SizedBox(width: 4),
                          Text(
                            app.room!.name,
                            style: const TextStyle(fontSize: 12, color: AppTheme.brandSecondary),
                          ),
                        ],
                      ),
                    ],
                    if (app.reason != null && app.reason!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Motivo: ${app.reason}',
                        style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
                      ),
                    ],
                    if (app.notes != null && app.notes!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Notas: ${app.notes}',
                        style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          // Action Buttons
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (app.isScheduled || app.isConfirmed) ...[
                    OutlinedButton.icon(
                      onPressed: () => _updateStatus(app, 'in_waiting_room'),
                      icon: const Icon(Icons.people_alt_outlined, size: 16),
                      label: const Text('En sala'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFC2410C),
                        side: const BorderSide(color: Color(0xFFFED7AA)),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _updateStatus(app, 'in_consultation'),
                      icon: const Icon(Icons.meeting_room_outlined, size: 16),
                      label: const Text('Iniciar Consulta'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF166534),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                  if (app.isInWaitingRoom) ...[
                    ElevatedButton.icon(
                      onPressed: () => _updateStatus(app, 'in_consultation'),
                      icon: const Icon(Icons.meeting_room_outlined, size: 16),
                      label: const Text('Pasar a Consulta'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF166534),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                  if (app.isInConsultation) ...[
                    ElevatedButton.icon(
                      onPressed: () {
                        final uri = Uri(
                          path: '/prescriptions/create',
                          queryParameters: {
                            if (app.patientId != null) 'patient_id': app.patientId.toString(),
                            if (app.roomId != null) 'room_id': app.roomId.toString(),
                          },
                        );
                        context.go(uri.toString());
                      },
                      icon: const Icon(Icons.description, size: 18),
                      label: const Text('Emitir Récipe'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.brandPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _updateStatus(app, 'completed'),
                      icon: const Icon(Icons.check_circle_outline, size: 16),
                      label: const Text('Finalizar Cita'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF166534),
                        side: const BorderSide(color: Color(0xFFBBF7D0)),
                      ),
                    ),
                  ],
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (app.patientId != null) ...[
                    IconButton(
                      icon: const Icon(Icons.photo_library_outlined, size: 18, color: AppTheme.brandPrimaryLight),
                      tooltip: 'Expediente multimedia (RX / Fotos)',
                      onPressed: () => context.go('/patients/${app.patientId}/media'),
                    ),
                  ],
                  if (!app.isCancelled && !app.isCompleted) ...[
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      tooltip: 'Editar / Reprogramar',
                      onPressed: () => _openEditModal(app),
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel_outlined, size: 18, color: AppTheme.brandError),
                      tooltip: 'Cancelar Cita',
                      onPressed: () => _cancelAppointment(app),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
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
          const Icon(Icons.event_available, size: 54, color: AppTheme.brandSecondary),
          const SizedBox(height: 16),
          const Text(
            'No hay citas programadas para este día',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.brandText),
          ),
          const SizedBox(height: 6),
          const Text(
            'Puede utilizar el botón a continuación para agendar una nueva consulta.',
            style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _openCreateModal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Programar Cita'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandPrimary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/appointment.dart';
import '../models/patient.dart';
import '../models/room.dart';
import '../services/api_service.dart';
import '../services/patient_service.dart';
import '../services/room_service.dart';
import 'api_error_banner.dart';

class AppointmentFormDialog extends StatefulWidget {
  final Appointment? appointment;
  final DateTime? initialDate;
  final int? initialPatientId;
  final List<Patient>? initialPatients;
  final List<Room>? initialRooms;
  final Future<void> Function(Appointment appointment)? onSave;

  const AppointmentFormDialog({
    super.key,
    this.appointment,
    this.initialDate,
    this.initialPatientId,
    this.initialPatients,
    this.initialRooms,
    this.onSave,
  });

  @override
  State<AppointmentFormDialog> createState() => _AppointmentFormDialogState();
}

class _AppointmentFormDialogState extends State<AppointmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final PatientService _patientService = PatientService();
  final RoomService _roomService = RoomService();

  List<Patient> _patients = [];
  List<Room> _rooms = [];
  bool _loadingData = true;
  String _errorMessage = '';
  Map<String, List<String>> _fieldErrors = {};

  int? _patientId;
  int? _roomId;
  late DateTime _date;
  late TimeOfDay _startTime;
  int _durationMinutes = 30;
  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();
  String _reminderChannel = 'email';
  bool _reminderEnabled = true;

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final app = widget.appointment;
    if (app != null) {
      _patientId = app.patientId;
      _roomId = app.roomId;
      _date = app.startsAt ?? widget.initialDate ?? DateTime.now();
      _startTime = app.startsAt != null
          ? TimeOfDay(hour: app.startsAt!.hour, minute: app.startsAt!.minute)
          : const TimeOfDay(hour: 9, minute: 0);
      if (app.startsAt != null && app.endsAt != null) {
        final diff = app.endsAt!.difference(app.startsAt!).inMinutes;
        if (diff > 0) _durationMinutes = diff;
      }
      _reasonController.text = app.reason ?? '';
      _notesController.text = app.notes ?? '';
      _reminderChannel = app.reminderChannel;
      _reminderEnabled = app.reminderEnabled;
    } else {
      _date = widget.initialDate ?? DateTime.now();
      _startTime = const TimeOfDay(hour: 9, minute: 0);
      if (widget.initialPatientId != null) {
        _patientId = widget.initialPatientId;
      }
    }
    _loadPrerequisites();
  }

  Future<void> _loadPrerequisites() async {
    if (widget.initialPatients != null && widget.initialRooms != null) {
      setState(() {
        _patients = widget.initialPatients!;
        _rooms = widget.initialRooms!;
        if (_rooms.isNotEmpty && _roomId == null) {
          _roomId = _rooms.first.id;
        }
        _loadingData = false;
      });
      return;
    }

    try {
      final patientsPaged = await _patientService.list();
      final roomsList = await _roomService.list();
      if (mounted) {
        setState(() {
          _patients = patientsPaged.items;
          _rooms = roomsList;
          if (_rooms.isNotEmpty && _roomId == null) {
            _roomId = _rooms.first.id;
          }
          _loadingData = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingData = false;
          _errorMessage = 'Error al cargar pacientes/consultorios: $e';
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null) {
      setState(() => _startTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEditing = widget.appointment != null;
    final startsAt = DateTime(_date.year, _date.month, _date.day, _startTime.hour, _startTime.minute);
    final endsAt = startsAt.add(Duration(minutes: _durationMinutes));

    return Dialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _loadingData
              ? const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                )
              : Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.calendar_month, color: palette.accent, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isEditing ? 'Editar Cita Médica' : 'Programar Nueva Cita',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        if (_errorMessage.isNotEmpty)
                          ApiErrorBanner(
                            error: _errorMessage,
                            onDismiss: () => setState(() => _errorMessage = ''),
                          ),
                        const SizedBox(height: 16),
                        // Paciente
                        DropdownButtonFormField<int>(
                          initialValue: _patientId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Paciente *',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          items: _patients.map((p) {
                            return DropdownMenuItem<int>(
                              value: p.id,
                              child: Text('${p.firstName} ${p.lastName} (${p.identification})', overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _patientId = val),
                          validator: (val) => val == null ? 'Seleccione un paciente' : null,
                        ),
                        const SizedBox(height: 14),
                        // Consultorio
                        DropdownButtonFormField<int?>(
                          initialValue: _roomId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Consultorio',
                            prefixIcon: Icon(Icons.local_hospital_outlined),
                          ),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('Sin consultorio asignado', overflow: TextOverflow.ellipsis),
                            ),
                            ..._rooms.map((r) {
                              return DropdownMenuItem<int?>(
                                value: r.id,
                                child: Text(r.name, overflow: TextOverflow.ellipsis),
                              );
                            }),
                          ],
                          onChanged: (val) => setState(() => _roomId = val),
                        ),
                        const SizedBox(height: 14),
                        // Fecha y Hora
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: _pickDate,
                                borderRadius: BorderRadius.circular(6),
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Fecha *',
                                    prefixIcon: Icon(Icons.calendar_today_outlined),
                                  ),
                                  child: Text(DateFormat('dd/MM/yyyy').format(_date)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                onTap: _pickStartTime,
                                borderRadius: BorderRadius.circular(6),
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Hora de inicio *',
                                    prefixIcon: Icon(Icons.access_time),
                                  ),
                                  child: Text(_startTime.format(context)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Duración
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Duración estimada:', style: TextStyle(fontSize: 13, color: palette.textSecondary)),
                                const SizedBox(width: 8),
                                DropdownButton<int>(
                                  value: _durationMinutes,
                                  items: const [
                                    DropdownMenuItem(value: 15, child: Text('15 minutos')),
                                    DropdownMenuItem(value: 30, child: Text('30 minutos')),
                                    DropdownMenuItem(value: 45, child: Text('45 minutos')),
                                    DropdownMenuItem(value: 60, child: Text('1 hora')),
                                    DropdownMenuItem(value: 90, child: Text('1 hora 30 min')),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) setState(() => _durationMinutes = v);
                                  },
                                ),
                              ],
                            ),
                            Text(
                              'Fin: ${DateFormat('HH:mm').format(endsAt)}',
                              style: TextStyle(fontWeight: FontWeight.bold, color: palette.accent),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Motivo
                        TextFormField(
                          controller: _reasonController,
                          decoration: InputDecoration(
                            labelText: 'Motivo de consulta',
                            hintText: 'Ej: Evaluación periódica, dolor lumbar...',
                            prefixIcon: const Icon(Icons.medical_services_outlined),
                            errorText: _fieldErrors['reason']?.first,
                          ),
                          onChanged: (val) {
                            if (_fieldErrors.containsKey('reason')) {
                              setState(() => _fieldErrors.remove('reason'));
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        // Notas
                        TextFormField(
                          controller: _notesController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Observaciones internas',
                            hintText: 'Instrucciones previas o notas para recepción...',
                            prefixIcon: Icon(Icons.note_alt_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Recordatorio
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Enviar recordatorio al paciente', style: TextStyle(fontSize: 14)),
                          subtitle: const Text('Notificación 24 horas antes por correo o mensajería', style: TextStyle(fontSize: 12)),
                          value: _reminderEnabled,
                          onChanged: (val) => setState(() => _reminderEnabled = val),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancelar'),
                            ),
                            ElevatedButton.icon(
                              onPressed: () async {
                                if (_formKey.currentState?.validate() == true) {
                                  final appointmentData = Appointment(
                                    id: widget.appointment?.id,
                                    patientId: _patientId,
                                    roomId: _roomId,
                                    startsAt: startsAt,
                                    endsAt: endsAt,
                                    reason: _reasonController.text.trim(),
                                    notes: _notesController.text.trim(),
                                    reminderChannel: _reminderChannel,
                                    reminderEnabled: _reminderEnabled,
                                    status: widget.appointment?.status ?? 'scheduled',
                                  );
                                  if (widget.onSave != null) {
                                    try {
                                      await widget.onSave!(appointmentData);
                                      if (context.mounted) Navigator.pop(context, appointmentData);
                                    } on ApiException catch (e) {
                                      if (context.mounted) {
                                        setState(() {
                                          _errorMessage = e.message;
                                          _fieldErrors = e.fieldErrors;
                                        });
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        setState(() => _errorMessage = e.toString());
                                      }
                                    }
                                  } else {
                                    Navigator.pop(context, appointmentData);
                                  }
                                }
                              },
                              icon: const Icon(Icons.check, size: 18),
                              label: Text(widget.onSave != null ? 'Guardar Cita' : (isEditing ? 'Guardar Cambios' : 'Agendar Cita')),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.accent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../config/api_config.dart';
import '../../config/theme.dart';
import '../../models/appointment.dart';
import '../../models/prescription.dart';
import '../../models/prescription_template.dart';
import '../../providers/auth_provider.dart';
import '../../providers/prescriptions_provider.dart';
import '../../providers/templates_provider.dart';
import '../../services/appointment_service.dart';
import '../../services/prescription_service.dart';
import '../../widgets/api_error_banner.dart';
import '../../widgets/appointment_form_dialog.dart';
import '../../widgets/signature_pad_dialog.dart';
import 'widgets/clinical_alerts_banner.dart';
import 'widgets/prescription_appointments_card.dart';
import 'widgets/prescription_dispensations_card.dart';
import 'widgets/prescription_medicaments_card.dart';
import 'widgets/prescription_patient_card.dart';
import 'widgets/prescription_prescriber_card.dart';
import 'widgets/prescription_show_header.dart';
import 'widgets/prescription_status_action_banner.dart';
import 'widgets/prescription_vitals_summary.dart';

class PrescriptionsShowScreen extends StatefulWidget {
  final int id;
  final AppointmentService? appointmentService;
  final PrescriptionService? prescriptionService;

  const PrescriptionsShowScreen({
    super.key,
    required this.id,
    this.appointmentService,
    this.prescriptionService,
  });

  @override
  State<PrescriptionsShowScreen> createState() => _PrescriptionsShowScreenState();
}

class _PrescriptionsShowScreenState extends State<PrescriptionsShowScreen> {
  late final AppointmentService _appointmentService = widget.appointmentService ?? AppointmentService();
  late final PrescriptionService _prescriptionService = widget.prescriptionService ?? PrescriptionService();

  Prescription? _prescription;
  bool _loading = true;
  String _error = '';
  List<Appointment> _patientAppointments = [];
  bool _loadingAppointments = false;

  @override
  void initState() {
    super.initState();
    _loadPrescription();
  }

  Future<void> _loadPrescription() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final p = await context.read<PrescriptionsProvider>().loadPrescription(widget.id);
      if (!mounted) return;
      setState(() {
        _prescription = p;
        _loading = false;
      });
      _loadAppointments();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadAppointments() async {
    final patientId = _prescription?.patientId ?? _prescription?.patient?.id;
    if (patientId == null) return;

    setState(() => _loadingAppointments = true);
    try {
      final paged = await _appointmentService.list(queryParams: {
        'patient_id': patientId.toString(),
        'per_page': '20',
      });
      if (mounted) {
        setState(() {
          _patientAppointments = paged.items;
          _loadingAppointments = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingAppointments = false);
      }
    }
  }

  Future<void> _openScheduleAppointmentDialog() async {
    final patientId = _prescription?.patientId ?? _prescription?.patient?.id;
    final roomId = _prescription?.roomId ?? _prescription?.room?.id;

    final newAppointment = await showDialog<Appointment>(
      context: context,
      builder: (ctx) => AppointmentFormDialog(
        initialPatientId: patientId,
        appointment: Appointment(
          patientId: patientId,
          roomId: roomId,
          reason: 'Cita de control - Receta #${widget.id}',
        ),
      ),
    );

    if (newAppointment != null && mounted) {
      try {
        await _appointmentService.create(newAppointment);
        await _loadAppointments();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('¡Cita de control agendada con éxito!'),
              backgroundColor: context.palette.success,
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

  Future<void> _updateAppointmentStatus(Appointment app, String newStatus) async {
    try {
      await _appointmentService.updateStatus(app.id, newStatus);
      await _loadAppointments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Estado de la cita actualizado.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar estado: $e')),
        );
      }
    }
  }

  Future<void> _saveAsTemplate() async {
    if (_prescription == null) return;

    final nameController = TextEditingController();
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Guardar como plantilla'),
          content: TextField(
            controller: nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nombre de la plantilla',
              hintText: 'Ej: Control mensual',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar'),
            ),
          ],
        ),
      );

      if (confirmed == true && mounted) {
        final p = _prescription!;
        final template = PrescriptionTemplate(
          name: nameController.text.isNotEmpty ? nameController.text : 'Plantilla de receta #${p.id}',
          medicaments: p.medicaments,
        );

        try {
          await context.read<TemplatesProvider>().saveTemplate(null, template);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Plantilla guardada correctamente')),
            );
          }
        } catch (e) {
          log(e.toString(), name: 'PrescriptionsShowScreen._saveAsTemplate', error: e);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error al guardar plantilla: $e')),
            );
          }
        }
      }
    } finally {
      nameController.dispose();
    }
  }

  Future<void> _handleSignAndEmit() async {
    if (_prescription == null) return;

    final auth = context.read<AuthProvider>();
    final prescriptionsProvider = context.read<PrescriptionsProvider>();
    final result = await showDialog<SignatureResult>(
      context: context,
      builder: (ctx) => SignaturePadDialog(
        initialSavedSignature: auth.user?.savedSignature,
      ),
    );

    if (result != null && mounted) {
      setState(() => _loading = true);
      try {
        final updated = await prescriptionsProvider.finishPrescription(
          widget.id,
          signature: result.signature,
          saveSignature: result.saveToProfile,
        );

        if (result.saveToProfile) {
          await auth.fetchProfile();
        }
        if (mounted) {
          setState(() {
            _prescription = updated;
            _loading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('¡Récipe médico emitido, sellado y firmado con éxito!'),
              backgroundColor: context.palette.success,
            ),
          );
        }
      } catch (e) {
        log(e.toString(), name: 'PrescriptionsShowScreen._handleSignAndEmit', error: e);
        if (mounted) {
          setState(() {
            _error = e.toString();
            _loading = false;
          });
        }
      }
    }
  }

  Future<void> _handleNullPrescription() async {
    if (_prescription == null) return;
    final palette = context.palette;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Anular Receta Médica'),
        content: const Text(
          '¿Está seguro de que desea anular esta receta médica? Esta acción revocará la validez legal del documento y no se podrá revertir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, Anular Receta'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _loading = true);
      try {
        final updated = await context.read<PrescriptionsProvider>().nullPrescription(widget.id);
        if (mounted) {
          setState(() {
            _prescription = updated;
            _loading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('La receta ha sido anulada.')),
          );
        }
      } catch (e) {
        log(e.toString(), name: 'PrescriptionsShowScreen._handleNullPrescription', error: e);
        if (mounted) {
          setState(() {
            _error = e.toString();
            _loading = false;
          });
        }
      }
    }
  }

  Future<void> _handleResendPrescription() async {
    if (_prescription == null) return;
    final patientEmail = _prescription!.patient?.email;
    final palette = context.palette;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reenviar Receta al Paciente'),
        content: Text(
          patientEmail != null && patientEmail.isNotEmpty
              ? '¿Desea reenviar la receta médica y el PDF firmado al correo del paciente ($patientEmail)?'
              : 'El paciente no tiene un correo electrónico registrado en su ficha. Para reenviarle la receta, actualice los datos del paciente con una dirección de correo válida.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          if (patientEmail != null && patientEmail.isNotEmpty)
            ElevatedButton.icon(
              icon: const Icon(Icons.send_rounded, size: 18),
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              label: const Text('Reenviar Receta'),
            ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _loading = true);
      try {
        await context.read<PrescriptionsProvider>().resendPrescription(widget.id);
        if (mounted) {
          setState(() => _loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('¡Receta reenviada con éxito a $patientEmail!'),
              backgroundColor: palette.success,
            ),
          );
        }
      } catch (e) {
        log(e.toString(), name: 'PrescriptionsShowScreen._handleResendPrescription', error: e);
        if (mounted) {
          setState(() {
            _error = e.toString();
            _loading = false;
          });
        }
      }
    }
  }

  Future<void> _copyVerificationLink() async {
    if (_prescription == null) return;
    final hash = _prescription!.prescriptionHash;
    if (hash == null || hash.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Esta receta no dispone de un código de verificación criptográfico emitido.'),
            backgroundColor: context.palette.warning,
          ),
        );
      }
      return;
    }
    final url = '${ApiConfig.webBaseUrl}/public/prescriptions/$hash';

    await Clipboard.setData(ClipboardData(text: url));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Enlace público de verificación copiado: $url'),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  Future<void> _shareViaWhatsAppMessage() async {
    if (_prescription == null) return;
    final p = _prescription!;
    final hash = p.prescriptionHash;
    if (hash == null || hash.trim().isEmpty) return;

    final verifyUrl = '${ApiConfig.webBaseUrl}/public/prescriptions/$hash';
    final patientName = p.patient != null ? '${p.patient!.firstName} ${p.patient!.lastName}'.trim() : 'Paciente';
    final msg = 'Hola $patientName, su récipe médico electrónico #${p.id} emitido con CreaMed está disponible. '
        'Verifique y descargue el documento aquí: $verifyUrl '
        '(utilice los últimos 4 dígitos de su cédula para desbloquearlo).';

    await Clipboard.setData(ClipboardData(text: msg));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Mensaje para WhatsApp/SMS copiado al portapapeles con el enlace de verificación.'),
          backgroundColor: context.palette.success,
        ),
      );
    }
  }

  Future<void> _handleRepeatPrescription() async {
    if (_prescription?.id == null) return;
    setState(() => _loading = true);
    try {
      final cloned = await context.read<PrescriptionsProvider>().clonePrescription(_prescription!.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Tratamiento repetido en un nuevo borrador.'),
            backgroundColor: context.palette.success,
          ),
        );
        context.go('/prescriptions/${cloned.id}/edit');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _downloadPdf() async {
    if (_prescription == null) return;
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Obteniendo documento PDF firmado...')),
      );
      final bytes = await _prescriptionService.getFile(widget.id);
      final fileName = 'receta_${_prescription!.id}.pdf';

      if (mounted) {
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => bytes,
          name: fileName,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al procesar el PDF: $e')),
        );
      }
    }
  }

  Future<void> _sharePdf() async {
    if (_prescription == null) return;
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preparando documento PDF para compartir...')),
      );
      final bytes = await _prescriptionService.getFile(widget.id);
      final fileName = 'receta_${_prescription!.id}.pdf';

      if (mounted) {
        await Printing.sharePdf(
          bytes: bytes,
          filename: fileName,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al compartir el PDF: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PrescriptionShowHeader(
          prescription: _prescription,
          onSaveAsTemplate: _saveAsTemplate,
        ),
        const SizedBox(height: 24),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error.isNotEmpty)
          ApiErrorBanner(
            error: _error,
            onDismiss: () => setState(() => _error = ''),
          )
        else if (_prescription != null)
          _buildContent(),
      ],
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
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
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: palette.primary)),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value, {Color? valueColor, bool mono = false}) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: palette.primary, letterSpacing: 0.8),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: valueColor ?? palette.textPrimary,
              fontFamily: mono ? 'monospace' : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final palette = context.palette;
    final p = _prescription!;

    return Column(
      children: [
        PrescriptionStatusActionBanner(
          prescription: p,
          onCopyVerificationLink: _copyVerificationLink,
          onDownloadPdf: _downloadPdf,
          onSharePdf: _sharePdf,
          onShareWhatsApp: _shareViaWhatsAppMessage,
          onRepeatPrescription: _handleRepeatPrescription,
          onResendPrescription: _handleResendPrescription,
          onNullPrescription: _handleNullPrescription,
          onSignAndEmit: _handleSignAndEmit,
        ),
        if (p.clinicalAlerts.isNotEmpty) ...[
          const SizedBox(height: 12),
          ClinicalAlertsBanner(alerts: p.clinicalAlerts),
        ],
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 650) {
              return Column(
                children: [
                  PrescriptionPatientCard(patient: p.patient),
                  const SizedBox(height: 12),
                  PrescriptionPrescriberCard(prescription: p),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: PrescriptionPatientCard(patient: p.patient)),
                const SizedBox(width: 8),
                Expanded(child: PrescriptionPrescriberCard(prescription: p)),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        PrescriptionVitalsSummary(prescription: p),
        const SizedBox(height: 8),
        _buildSection(
          title: 'Diagnóstico y tratamiento',
          children: [
            if (p.allergy != null && p.allergy!.isNotEmpty)
              _infoItem('Alergias', p.allergy!, valueColor: palette.error),
            _infoItem('Diagnóstico', p.diagnostic ?? '-', valueColor: palette.textPrimary),
            if (p.diet != null && p.diet!.isNotEmpty)
              _infoItem('Dieta', p.diet!, valueColor: palette.textPrimary),
          ],
        ),
        const SizedBox(height: 8),
        PrescriptionMedicamentsCard(medicaments: p.medicaments),
        const SizedBox(height: 8),
        PrescriptionDispensationsCard(
          medicaments: p.medicaments,
          dispensations: p.dispensations,
        ),
        const SizedBox(height: 8),
        PrescriptionAppointmentsCard(
          appointments: _patientAppointments,
          loading: _loadingAppointments,
          onSchedule: _openScheduleAppointmentDialog,
          onUpdateStatus: _updateAppointmentStatus,
        ),
        if (p.comments != null && p.comments!.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildSection(
            title: 'Notas adicionales / Advertencias al Farmacéutico',
            children: [Text(p.comments!, style: TextStyle(fontSize: 15, color: palette.textPrimary))],
          ),
        ],
      ],
    );
  }
}

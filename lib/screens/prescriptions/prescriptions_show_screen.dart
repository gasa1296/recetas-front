import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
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
import '../../widgets/appointment_form_dialog.dart';
import '../../widgets/signature_pad_dialog.dart';
import '../../widgets/api_error_banner.dart';
import 'dart:developer';

class PrescriptionsShowScreen extends StatefulWidget {
  final int id;

  const PrescriptionsShowScreen({super.key, required this.id});

  @override
  State<PrescriptionsShowScreen> createState() => _PrescriptionsShowScreenState();
}

class _PrescriptionsShowScreenState extends State<PrescriptionsShowScreen> {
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
      final paged = await AppointmentService().list(queryParams: {
        'patient_id': patientId.toString(),
        'per_page': '20',
      });
      if (mounted) {
        setState(() {
          _patientAppointments = paged.items;
          _loadingAppointments = false;
        });
      }
    } catch (e) {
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
        await AppointmentService().create(newAppointment);
        await _loadAppointments();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Cita de control agendada con éxito!'),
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

  Future<void> _updateAppointmentStatus(Appointment app, String newStatus) async {
    try {
      await AppointmentService().updateStatus(app.id, newStatus);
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
            const SnackBar(
              content: Text('¡Récipe médico emitido, sellado y firmado con éxito!'),
              backgroundColor: Color(0xFF166534),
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
              backgroundColor: const Color(0xFFDC2626),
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
                backgroundColor: const Color(0xFF0284C7),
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
              backgroundColor: const Color(0xFF166534),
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
    final hash = _prescription!.prescriptionHash ?? _prescription!.id.toString();
    final url = '${ApiConfig.baseUrl}/public/prescriptions/$hash';

    await Clipboard.setData(ClipboardData(text: url));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Enlace público copiado: $url'),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  Future<void> _downloadPdf() async {
    if (_prescription == null) return;
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Obteniendo documento PDF firmado...')),
      );
      final bytes = await PrescriptionService().getFile(widget.id);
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
      final bytes = await PrescriptionService().getFile(widget.id);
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

  Color _getStatusBgColor(Prescription p) {
    if (p.isDraft) return const Color(0xFFFEF3C7);
    if (p.isActive) return const Color(0xFFDCFCE7);
    if (p.isPartiallyDispensed) return const Color(0xFFE0F2FE);
    if (p.isFullyDispensed) return const Color(0xFFE0E7FF);
    if (p.isExpired) return const Color(0xFFFEE2E2);
    if (p.isNulled) return const Color(0xFFF3E8FF);
    return const Color(0xFFF1F5F9);
  }

  Color _getStatusTextColor(Prescription p) {
    if (p.isDraft) return const Color(0xFF92400E);
    if (p.isActive) return const Color(0xFF166534);
    if (p.isPartiallyDispensed) return const Color(0xFF0369A1);
    if (p.isFullyDispensed) return const Color(0xFF3730A3);
    if (p.isExpired) return const Color(0xFF991B1B);
    if (p.isNulled) return const Color(0xFF6B21A8);
    return const Color(0xFF475569);
  }

  String _getStatusLabel(Prescription p) {
    if (p.isDraft) return 'Borrador';
    if (p.isActive) return 'Activa / Emitida';
    if (p.isPartiallyDispensed) return 'Dispensada Parcial';
    if (p.isFullyDispensed) return 'Dispensada Total';
    if (p.isExpired) return 'Vencida';
    if (p.isNulled) return 'Anulada';
    return p.prettyStatus ?? 'Desconocido';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 24),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error.isNotEmpty)
          _buildError()
        else if (_prescription != null)
          _buildContent(),
      ],
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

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
                            'INFORMACIÓN DE LA RECETA',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandSecondary, letterSpacing: 1.5),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Detalles de la receta',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                          ),
                        ],
                      ),
                    ),
                    if (_prescription != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusBgColor(_prescription!),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _getStatusLabel(_prescription!),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _getStatusTextColor(_prescription!),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_prescription != null)
                      OutlinedButton.icon(
                        onPressed: _saveAsTemplate,
                        icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFF0F9FF),
                          foregroundColor: AppTheme.brandPrimary,
                          side: const BorderSide(color: AppTheme.brandBorder),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        label: const Text('Guardar como plantilla', style: TextStyle(fontSize: 12)),
                      ),
                    OutlinedButton(
                      onPressed: () => context.go('/prescriptions'),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFFF1F5F9),
                        foregroundColor: const Color(0xFF374151),
                        side: const BorderSide(color: AppTheme.brandBorder),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      child: const Text('Volver a la lista', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INFORMACIÓN DE LA RECETA',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandSecondary, letterSpacing: 1.5),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Detalles de la receta',
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        if (_prescription != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getStatusBgColor(_prescription!),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _getStatusLabel(_prescription!),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _getStatusTextColor(_prescription!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: _saveAsTemplate,
                            icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFF0F9FF),
                              foregroundColor: AppTheme.brandPrimary,
                              side: const BorderSide(color: AppTheme.brandBorder),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            ),
                            label: const Text('Guardar como plantilla'),
                          ),
                        ],
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: () => context.go('/prescriptions'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFF1F5F9),
                            foregroundColor: const Color(0xFF374151),
                            side: const BorderSide(color: AppTheme.brandBorder),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          child: const Text('Volver a la lista'),
                        ),
                      ],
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

  Widget _buildError() {
    return ApiErrorBanner(
      error: _error,
      onDismiss: () => setState(() => _error = ''),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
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
          Row(
            children: [
              Container(width: 4, height: 20, decoration: BoxDecoration(
                color: AppTheme.brandPrimary,
                borderRadius: BorderRadius.circular(2),
              )),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value, {Color? valueColor, bool mono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary, letterSpacing: 0.8),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: valueColor ?? AppTheme.brandPrimaryLight,
              fontFamily: mono ? 'monospace' : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final p = _prescription!;

    return Column(
      children: [
        _buildStatusActionBanner(p),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 650) {
              return Column(
                children: [
                  _buildPatientCard(p),
                  const SizedBox(height: 12),
                  _buildPrescriberCard(p),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildPatientCard(p)),
                const SizedBox(width: 8),
                Expanded(child: _buildPrescriberCard(p)),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        _buildVitalSignsSection(p),
        const SizedBox(height: 8),
        _buildDiagnosisSection(p),
        const SizedBox(height: 8),
        _buildMedicamentsSection(p),
        const SizedBox(height: 8),
        _buildAppointmentsSection(p),
        if (p.comments != null && p.comments!.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildSection(
            title: 'Notas adicionales / Advertencias al Farmacéutico',
            children: [Text(p.comments!, style: const TextStyle(fontSize: 15, color: AppTheme.brandPrimaryLight))],
          ),
        ],
      ],
    );
  }

  Widget _buildStatusActionBanner(Prescription p) {
    if (p.isNulled) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF5FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD8B4FE)),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel, color: Color(0xFF9333EA), size: 28),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Receta Médica Anulada',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF6B21A8)),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Esta receta médica ha sido revocada por el facultativo emisor. Carece de validez legal y farmacéutica.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF7E22CE)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (p.isActive || p.isPartiallyDispensed || p.isFullyDispensed) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFBBF7D0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified, color: Color(0xFF16A34A), size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    p.isFullyDispensed
                        ? 'Récipe completamente dispensado'
                        : (p.isPartiallyDispensed ? 'Récipe parcialmente dispensado' : 'Récipe oficial emitido y firmado'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF166534)),
                  ),
                ),
                if (p.expiresAt != null)
                  Text(
                    'Expira: ${p.expiresAt}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF15803D), fontWeight: FontWeight.w500),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                ElevatedButton.icon(
                  onPressed: _copyVerificationLink,
                  icon: const Icon(Icons.qr_code_2, size: 18),
                  label: const Text('Copiar enlace QR de verificación'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _downloadPdf,
                  icon: const Icon(Icons.print, size: 18),
                  label: const Text('Ver / Imprimir PDF'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF166534),
                    side: const BorderSide(color: Color(0xFF86EFAC)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _sharePdf,
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text('Compartir / Guardar PDF'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1D4ED8),
                    side: const BorderSide(color: Color(0xFF93C5FD)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                if (p.isActive) ...[
                  ElevatedButton.icon(
                    onPressed: _handleResendPrescription,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Reenviar al paciente'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _handleNullPrescription,
                    icon: const Icon(Icons.block, size: 18, color: Color(0xFFDC2626)),
                    label: const Text('Anular receta', style: TextStyle(color: Color(0xFFDC2626))),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    if (p.isDraft) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 600;
            final content = Row(
              children: [
                const Icon(Icons.edit_note, color: Color(0xFFD97706), size: 36),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Receta en modo Borrador',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Esta receta aún no ha sido emitida formalmente. Puede modificarla o firmarla con su rúbrica para sellar el récipe oficial.',
                        style: TextStyle(fontSize: 13, color: Color(0xFFB45309)),
                      ),
                    ],
                  ),
                ),
              ],
            );

            final actions = Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => context.go('/prescriptions/${p.id}/edit'),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Editar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF92400E),
                    side: const BorderSide(color: Color(0xFFFCD34D)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _handleSignAndEmit,
                  icon: const Icon(Icons.draw, size: 18),
                  label: const Text('Firmar y Emitir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.brandPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            );

            if (isCompact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  content,
                  const SizedBox(height: 14),
                  actions,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: content),
                const SizedBox(width: 16),
                actions,
              ],
            );
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildPatientCard(Prescription p) {
    return _buildSection(
      title: 'Información del paciente',
      children: [
        _infoItem('Nombre completo', '${p.patient?.firstName ?? ''} ${p.patient?.lastName ?? ''}'),
        if (p.patient?.identification.isNotEmpty == true)
          _infoItem('Identificación', p.patient!.identification, mono: true),
        if (p.patient?.email.isNotEmpty == true)
          _infoItem('Correo electrónico', p.patient!.email),
        if (p.patient?.gender.isNotEmpty == true)
          _infoItem('Género', p.patient!.gender == 'M' ? 'Masculino' : p.patient!.gender == 'F' ? 'Femenino' : 'Otro'),
        if (p.patient?.birthDate != null)
          _infoItem('Fecha de nacimiento', p.patient!.birthDate!),
        if (p.patient?.phone.isNotEmpty == true)
          _infoItem('Teléfonos', p.patient!.phone.join(', ')),
      ],
    );
  }

  Widget _buildPrescriberCard(Prescription p) {
    return _buildSection(
      title: 'Información del prescriptor',
      children: [
        _infoItem('Doctor', p.user?.fullName ?? ''),
        if (p.user?.identification.isNotEmpty == true)
          _infoItem('Cédula de Identidad', p.user!.identification, mono: true),
        if (p.specialty?.identification.medicRegistration.isNotEmpty == true)
          _infoItem('Registro MPPS', p.specialty!.identification.medicRegistration, mono: true),
        if (p.specialty?.name.isNotEmpty == true)
          _infoItem('Especialidad', p.specialty!.name),
        if (p.room != null) ...[
          _infoItem('Consultorio', p.room!.name),
          if (p.room!.identification.isNotEmpty)
            _infoItem('RIF del Establecimiento', p.room!.identification, mono: true),
          if (p.room!.address.isNotEmpty)
            _infoItem('Dirección del Establecimiento', p.room!.address),
        ],
      ],
    );
  }

  Widget _buildVitalSignsSection(Prescription p) {
    final signs = [
      ('Temp', p.temp, ' °C'),
      ('Peso', p.weight, ' kg'),
      ('Altura', p.height, ' cm'),
      ('Presión arterial', p.pressure, ''),
      ('Saturación de oxígeno', p.saturation, ' %'),
      ('Pulso (PPM)', p.ppm, ''),
    ];

    return _buildSection(
      title: 'Signos vitales',
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: signs.map((s) {
            return Container(
              width: 140,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.brandBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.$1, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary)),
                  const SizedBox(height: 2),
                  Text(
                    s.$2 != null && s.$2!.isNotEmpty ? '${s.$2}${s.$3}' : '-',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.brandPrimaryLight),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDiagnosisSection(Prescription p) {
    return _buildSection(
      title: 'Diagnóstico y tratamiento',
      children: [
        if (p.allergy != null && p.allergy!.isNotEmpty)
          _infoItem('Alergias', p.allergy!, valueColor: AppTheme.brandError),
        _infoItem('Diagnóstico', p.diagnostic ?? '-', valueColor: AppTheme.brandPrimaryLight),
        if (p.diet != null && p.diet!.isNotEmpty)
          _infoItem('Dieta', p.diet!, valueColor: AppTheme.brandPrimaryLight),
      ],
    );
  }

  Widget _buildMedicamentsSection(Prescription p) {
    return _buildSection(
      title: 'Órdenes de medicamentos',
      children: [
        if (p.medicaments != null && p.medicaments!.isNotEmpty)
          ...p.medicaments!.map((med) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    med.activeIngredient,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.brandPrimaryLight),
                  ),
                  Text(
                    '${med.type} · ${med.group}',
                    style: const TextStyle(fontSize: 13, color: AppTheme.brandPrimary),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      if (med.concentration.isNotEmpty)
                        _miniInfo('Concentración', med.concentration),
                      _miniInfo('Dosificación', med.dosage),
                      _miniInfo('Frecuencia', med.frequency),
                      _miniInfo('Duración', med.duration),
                      if (med.medicamentQuantity != null)
                        _miniInfo('Cantidad', med.medicamentQuantity.toString()),
                      if (med.recommendedBrand != null && med.recommendedBrand!.isNotEmpty)
                        _miniInfo('Marca sugerida', med.recommendedBrand!),
                    ],
                  ),
                ],
              ),
            );
          })
        else
          const Text('No hay medicamentos prescritos.', style: TextStyle(color: AppTheme.brandPrimary)),
      ],
    );
  }

  Widget _miniInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1F2937))),
      ],
    );
  }

  Widget _buildAppointmentsSection(Prescription p) {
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
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.brandAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_patientAppointments.length} cita(s)',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _openScheduleAppointmentDialog,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Programar Cita de Control'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.brandAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loadingAppointments)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_patientAppointments.isEmpty)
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
                  const Icon(Icons.event_available_outlined, size: 32, color: AppTheme.brandSecondary),
                  const SizedBox(height: 8),
                  const Text(
                    'No hay citas de control o seguimiento programadas para este paciente.',
                    style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _openScheduleAppointmentDialog,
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
              children: _patientAppointments.map((app) {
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
                        child: const Icon(Icons.calendar_today, size: 20, color: AppTheme.brandAccent),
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
                                    _formatAppointmentDate(app.startsAt),
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                                  ),
                                ),
                                _buildAppointmentStatusBadge(app.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (app.room != null) ...[
                                  const Icon(Icons.meeting_room_outlined, size: 14, color: AppTheme.brandSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    app.room!.name,
                                    style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                const Icon(Icons.timer_outlined, size: 14, color: AppTheme.brandSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  '${app.durationMinutes} minutos',
                                  style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary),
                                ),
                              ],
                            ),
                            if (app.reason != null && app.reason!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Motivo: ${app.reason!}',
                                style: const TextStyle(fontSize: 13, color: AppTheme.brandText, fontWeight: FontWeight.w500),
                              ),
                            ],
                            if (app.notes != null && app.notes!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Notas: ${app.notes!}',
                                style: const TextStyle(fontSize: 12, color: AppTheme.brandSecondary, fontStyle: FontStyle.italic),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        tooltip: 'Actualizar estado',
                        icon: const Icon(Icons.more_vert, size: 18, color: AppTheme.brandSecondary),
                        onSelected: (newStatus) => _updateAppointmentStatus(app, newStatus),
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(value: 'confirmed', child: Text('Confirmar Cita')),
                          const PopupMenuItem(value: 'in_waiting_room', child: Text('En Sala de Espera')),
                          const PopupMenuItem(value: 'in_consultation', child: Text('En Consulta')),
                          const PopupMenuItem(value: 'completed', child: Text('Marcar Completada')),
                          const PopupMenuItem(value: 'cancelled', child: Text('Cancelar Cita')),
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

  String _formatAppointmentDate(DateTime? date) {
    if (date == null) return 'Fecha no definida';
    try {
      return DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy · hh:mm a', 'es').format(date);
    } catch (_) {
      const months = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
      return '${date.day} ${months[date.month - 1]} ${date.year} · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
  }

  Widget _buildAppointmentStatusBadge(String status) {
    Color bg;
    Color text;
    String label;

    switch (status) {
      case 'confirmed':
        bg = const Color(0xFFDCFCE7);
        text = const Color(0xFF166534);
        label = 'Confirmada';
        break;
      case 'in_waiting_room':
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFF92400E);
        label = 'En Espera';
        break;
      case 'in_consultation':
        bg = const Color(0xFFEDE9FE);
        text = const Color(0xFF6B21A8);
        label = 'En Consulta';
        break;
      case 'completed':
        bg = const Color(0xFFE0E7FF);
        text = const Color(0xFF3730A3);
        label = 'Completada';
        break;
      case 'cancelled':
        bg = const Color(0xFFF1F5F9);
        text = const Color(0xFF64748B);
        label = 'Cancelada';
        break;
      case 'no_show':
        bg = const Color(0xFFFEE2E2);
        text = const Color(0xFF991B1B);
        label = 'No Asistió';
        break;
      case 'scheduled':
      default:
        bg = const Color(0xFFE0F2FE);
        text = const Color(0xFF0369A1);
        label = 'Programada';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: text),
      ),
    );
  }
}

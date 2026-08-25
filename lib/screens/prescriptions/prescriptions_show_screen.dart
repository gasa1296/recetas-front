import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/prescription.dart';
import '../../models/prescription_template.dart';
import '../../providers/prescriptions_provider.dart';
import '../../providers/templates_provider.dart';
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
  String? _signature;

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
      setState(() {
        _prescription = p;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _saveAsTemplate() async {
    if (_prescription == null) return;

    final nameController = TextEditingController();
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
  }

  Future<void> _handleActivate() async {
    if (_prescription == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Activar receta'),
        content: const Text('¿Estás seguro de que deseas activar esta receta?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Activar')),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final updated = await context.read<PrescriptionsProvider>().finishPrescription(
              widget.id,
              signature: _signature,
            );
        setState(() => _prescription = updated);
      } catch (e) {
        log(e.toString(), name: 'PrescriptionsShowScreen._handleActivate', error: e);
        setState(() => _error = e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                if (_loading)
                  const Center(child: CircularProgressIndicator())
                else if (_error.isNotEmpty)
                  _buildError()
                else if (_prescription != null)
                  _buildContent(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
                    color: _prescription!.status == 1
                        ? AppTheme.brandSuccess.withValues(alpha: 0.1)
                        : AppTheme.brandWarning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _prescription!.prettyStatus ?? 'Borrador',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _prescription!.status == 1
                          ? const Color(0xFF166534)
                          : const Color(0xFF854D0E),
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
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.brandError.withValues(alpha: 0.06),
        border: Border.all(color: AppTheme.brandError.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(_error, style: const TextStyle(color: AppTheme.brandError, fontSize: 13)),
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
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildPatientCard(p)),
            const SizedBox(width: 8),
            Expanded(child: _buildPrescriberCard(p)),
          ],
        ),
        const SizedBox(height: 8),
        _buildVitalSignsSection(p),
        const SizedBox(height: 8),
        _buildDiagnosisSection(p),
        const SizedBox(height: 8),
        _buildMedicamentsSection(p),
        if (p.comments != null && p.comments!.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildSection(
            title: 'Notas adicionales / Advertencias al Farmacéutico',
            children: [Text(p.comments!, style: const TextStyle(fontSize: 15, color: AppTheme.brandPrimaryLight))],
          ),
        ],
        if (p.isDraft) ...[
          const SizedBox(height: 8),
          _buildSignatureSection(),
        ],
      ],
    );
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

  Widget _buildSignatureSection() {
    return _buildSection(
      title: 'Firma digital',
      children: [
        const Text(
          'Firma a continuación para activar la receta.',
          style: TextStyle(fontSize: 13, color: AppTheme.brandPrimary),
        ),
        const SizedBox(height: 16),
        _SignaturePad(
          onSignatureChanged: (sig) => _signature = sig,
          onActivate: _handleActivate,
        ),
      ],
    );
  }
}

class _SignaturePad extends StatefulWidget {
  final ValueChanged<String?> onSignatureChanged;
  final VoidCallback onActivate;

  const _SignaturePad({required this.onSignatureChanged, required this.onActivate});

  @override
  State<_SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<_SignaturePad> {
  final List<Offset?> _points = [];

  void _clear() {
    setState(() => _points.clear());
    widget.onSignatureChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.brandBorder,
              width: 2,
            ),
          ),
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() => _points.add(details.localPosition));
            },
            onPanEnd: (details) {
              _points.add(null);
            },
            child: CustomPaint(
              painter: _SignaturePainter(_points),
              size: const Size(double.infinity, 160),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            OutlinedButton(
              onPressed: _clear,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
                side: const BorderSide(color: AppTheme.brandBorder),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: const Text('Limpiar'),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: widget.onActivate,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: const Text('Activar receta'),
            ),
          ],
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.brandPrimary
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}

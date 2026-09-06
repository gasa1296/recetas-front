import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/examination.dart';
import '../services/api_service.dart';
import 'api_error_banner.dart';

class ExaminationFormData {
  final String name;
  final String type;
  final DateTime? examinedAt;
  final String? laboratoryName;
  final String? findings;
  final String status;
  final Uint8List? fileBytes;
  final String? filename;

  ExaminationFormData({
    required this.name,
    required this.type,
    this.examinedAt,
    this.laboratoryName,
    this.findings,
    this.status = 'completed',
    this.fileBytes,
    this.filename,
  });
}

class ExaminationFormDialog extends StatefulWidget {
  final Examination? examination;
  final Future<void> Function(ExaminationFormData formData)? onSave;

  const ExaminationFormDialog({
    super.key,
    this.examination,
    this.onSave,
  });

  @override
  State<ExaminationFormDialog> createState() => _ExaminationFormDialogState();
}

class _ExaminationFormDialogState extends State<ExaminationFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _labController;
  late final TextEditingController _findingsController;
  late String _type;
  late String _status;
  DateTime? _examinedAt;

  Uint8List? _fileBytes;
  String? _filename;
  int? _fileSize;
  bool _isPdf = false;
  String _errorMessage = '';
  Map<String, List<String>> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    final exam = widget.examination;
    _nameController = TextEditingController(text: exam?.name ?? '');
    _labController = TextEditingController(text: exam?.laboratoryName ?? '');
    _findingsController = TextEditingController(text: exam?.findings ?? '');
    _type = exam?.type ?? 'laboratory';
    _status = exam?.status ?? 'completed';
    _examinedAt = exam?.examinedAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _labController.dispose();
    _findingsController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
      );

      if (file != null) {
        final bytes = await file.readAsBytes();
        final ext = file.extension?.toLowerCase() ?? '';
        setState(() {
          _fileBytes = bytes;
          _filename = file.name;
          _fileSize = bytes.length;
          _isPdf = ext == 'pdf';
          _errorMessage = '';
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error al seleccionar archivo: $e');
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _examinedAt ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _examinedAt = picked);
    }
  }

  String _formatSize(int bytes) {
    if (bytes >= 1048576) {
      return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.examination != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.biotech, color: AppTheme.brandPrimary, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isEditing ? 'Editar Examen Clínico' : 'Registrar Nuevo Examen',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.brandText,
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
                  const SizedBox(height: 18),
                  // Nombre del examen
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nombre del Estudio o Examen *',
                      hintText: 'Ej: Perfil 20, Biometría Hemática, Urocultivo...',
                      prefixIcon: const Icon(Icons.assignment_outlined),
                      errorText: _fieldErrors['name']?.first,
                    ),
                    onChanged: (val) {
                      if (_fieldErrors.containsKey('name')) {
                        setState(() => _fieldErrors.remove('name'));
                      }
                    },
                    validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese el nombre del examen' : null,
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 460;
                      final typeField = DropdownButtonFormField<String>(
                        initialValue: _type,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de Examen *',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'laboratory', child: Text('Laboratorio Clínico', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'imaging', child: Text('Imagenología / Eco', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'pathology', child: Text('Anatomía Patológica', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'cardiology', child: Text('Cardiología', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'other', child: Text('Otro Estudio', overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _type = val);
                        },
                      );

                      final statusField = DropdownButtonFormField<String>(
                        initialValue: _status,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Estado *',
                          prefixIcon: Icon(Icons.flag_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'completed', child: Text('Completado', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'pending', child: Text('Pendiente', overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'reviewed', child: Text('Revisado', overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _status = val);
                        },
                      );

                      final dateField = InkWell(
                        onTap: _selectDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Fecha de Realización',
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                          ),
                          child: Text(
                            _examinedAt != null
                                ? DateFormat('dd/MM/yyyy').format(_examinedAt!)
                                : 'Seleccionar fecha',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      );

                      final labField = TextFormField(
                        controller: _labController,
                        decoration: InputDecoration(
                          labelText: 'Laboratorio o Centro',
                          hintText: 'Ej: Laboratorio Pasteur',
                          prefixIcon: const Icon(Icons.business_outlined),
                          errorText: _fieldErrors['laboratory_name']?.first,
                        ),
                        onChanged: (val) {
                          if (_fieldErrors.containsKey('laboratory_name')) {
                            setState(() => _fieldErrors.remove('laboratory_name'));
                          }
                        },
                      );

                      if (isCompact) {
                        return Column(
                          children: [
                            typeField,
                            const SizedBox(height: 14),
                            statusField,
                            const SizedBox(height: 14),
                            dateField,
                            const SizedBox(height: 14),
                            labField,
                          ],
                        );
                      }

                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: typeField),
                              const SizedBox(width: 12),
                              Expanded(child: statusField),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(child: dateField),
                              const SizedBox(width: 12),
                              Expanded(child: labField),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  // Hallazgos y valores alterados
                  TextFormField(
                    controller: _findingsController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Hallazgos Clínicos / Valores Alterados',
                      hintText: 'Ej: Glicemia: 145 mg/dL (Elevada), HbA1c: 7.2%, Leucocitosis...',
                      prefixIcon: Icon(Icons.notes_outlined),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Adjuntar archivo PDF o imagen
                  if (!isEditing) ...[
                    const Text(
                      'Documento Adjunto (PDF o Imagen escaneada):',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.brandText),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickFile,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 90,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _fileBytes != null ? AppTheme.brandPrimary : const Color(0xFFCBD5E1),
                            width: _fileBytes != null ? 2 : 1,
                          ),
                        ),
                        child: _fileBytes == null
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.picture_as_pdf, color: Color(0xFFE11D48), size: 28),
                                  SizedBox(width: 12),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Adjuntar Reporte en PDF o Imagen',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.brandPrimary),
                                      ),
                                      Text('PDF, JPG, PNG (máx. 25 MB)', style: TextStyle(fontSize: 11, color: AppTheme.brandSecondary)),
                                    ],
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Container(
                                    width: 86,
                                    height: 86,
                                    decoration: BoxDecoration(
                                      color: _isPdf ? const Color(0xFFFEE2E2) : const Color(0xFFE0F2FE),
                                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
                                    ),
                                    child: Icon(
                                      _isPdf ? Icons.picture_as_pdf : Icons.image,
                                      size: 38,
                                      color: _isPdf ? const Color(0xFFDC2626) : const Color(0xFF0284C7),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _filename ?? '',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(_formatSize(_fileSize ?? 0), style: const TextStyle(fontSize: 11, color: AppTheme.brandSecondary)),
                                        const SizedBox(height: 4),
                                        const Text('Clic para cambiar de archivo', style: TextStyle(fontSize: 10, color: AppTheme.brandPrimaryLight)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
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
                            final formData = ExaminationFormData(
                              name: _nameController.text.trim(),
                              type: _type,
                              examinedAt: _examinedAt,
                              laboratoryName: _labController.text.trim().isNotEmpty ? _labController.text.trim() : null,
                              findings: _findingsController.text.trim().isNotEmpty ? _findingsController.text.trim() : null,
                              status: _status,
                              fileBytes: _fileBytes,
                              filename: _filename,
                            );
                            if (widget.onSave != null) {
                              try {
                                await widget.onSave!(formData);
                                if (context.mounted) Navigator.pop(context, formData);
                              } on ApiException catch (e) {
                                if (mounted) {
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
                              Navigator.pop(context, formData);
                            }
                          }
                        },
                        icon: Icon(isEditing ? Icons.save : Icons.check, size: 18),
                        label: Text(isEditing ? 'Guardar Cambios' : 'Registrar Examen'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.brandPrimary,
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

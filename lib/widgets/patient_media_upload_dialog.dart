import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../config/theme.dart';
import 'api_error_banner.dart';

class MediaUploadResult {
  final Uint8List? bytes;
  final String? filePath;
  final String filename;
  final String category;
  final String? title;
  final String? description;
  final String? evolutionStage;

  MediaUploadResult({
    this.bytes,
    this.filePath,
    required this.filename,
    required this.category,
    this.title,
    this.description,
    this.evolutionStage,
  });
}

class PatientMediaUploadDialog extends StatefulWidget {
  final int patientId;

  const PatientMediaUploadDialog({
    super.key,
    required this.patientId,
  });

  @override
  State<PatientMediaUploadDialog> createState() => _PatientMediaUploadDialogState();
}

class _PatientMediaUploadDialogState extends State<PatientMediaUploadDialog> {
  final _formKey = GlobalKey<FormState>();

  Uint8List? _fileBytes;
  String? _filePath;
  String? _filename;
  int? _fileSize;
  bool _isImage = false;

  String _category = 'rx';
  String? _evolutionStage;
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _errorMessage = '';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'mp4', 'mov', 'pdf'],
      );

      if (file != null) {
        final ext = file.extension?.toLowerCase() ?? '';
        final isImg = ['jpg', 'jpeg', 'png', 'webp'].contains(ext);
        final path = !kIsWeb ? file.path : null;
        final bytes = (path == null || isImg) ? await file.readAsBytes() : null;
        setState(() {
          _filePath = path;
          _fileBytes = bytes;
          _filename = file.name;
          _fileSize = bytes?.length;
          _isImage = isImg;
          if (_titleController.text.trim().isEmpty) {
            _titleController.text = file.name.split('.').first;
          }
          _errorMessage = '';
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error al seleccionar archivo: $e');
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
    final palette = context.palette;
    final hasSelection = _fileBytes != null || (_filePath != null && _filePath!.isNotEmpty);

    return Dialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550),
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
                      Icon(Icons.add_photo_alternate, color: palette.primary, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Cargar Archivo Clínico',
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
                  InkWell(
                    onTap: _pickFile,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 140,
                      decoration: BoxDecoration(
                        color: palette.surfaceMuted,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: hasSelection ? palette.primary : palette.border,
                          width: hasSelection ? 2 : 1,
                        ),
                      ),
                      child: !hasSelection
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.cloud_upload_outlined, size: 40, color: palette.primary),
                                const SizedBox(height: 8),
                                Text(
                                  'Haga clic para seleccionar foto, RX o video',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: palette.textPrimary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'JPG, PNG, WEBP, MP4 (máx. 50 MB)',
                                  style: TextStyle(fontSize: 12, color: palette.textSecondary),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                if (_isImage && _fileBytes != null)
                                  ClipRRect(
                                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
                                    child: Image.memory(
                                      _fileBytes!,
                                      width: 140,
                                      height: 140,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                else
                                  Container(
                                    width: 140,
                                    height: 140,
                                    color: palette.border,
                                    child: Icon(Icons.video_file, size: 50, color: palette.primary),
                                  ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _filename ?? '',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: palette.textPrimary),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _fileSize != null && _fileSize! > 0
                                            ? _formatSize(_fileSize!)
                                            : 'Listo para envío por streaming',
                                        style: TextStyle(fontSize: 12, color: palette.textSecondary),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Haga clic para cambiar de archivo',
                                        style: TextStyle(fontSize: 11, color: palette.accent),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Categoría médica
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Categoría Clínica *',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'rx',
                        child: Text('Rayos X (RX) / Imagenología', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'skin_lesion',
                        child: Text('Lesión en Piel / Dermatología', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'clinical_photo',
                        child: Text('Fotografía Clínica', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'procedure_video',
                        child: Text('Video de Procedimiento / Marcha', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'general',
                        child: Text('General / Otro', overflow: TextOverflow.ellipsis),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  // Etapa evolutiva (relevante para lesiones o tratamientos)
                  if (_category == 'skin_lesion' || _category == 'clinical_photo') ...[
                    DropdownButtonFormField<String?>(
                      initialValue: _evolutionStage,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Etapa Evolutiva (Opcional)',
                        prefixIcon: Icon(Icons.timeline),
                      ),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('Sin especificar', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'before_treatment', child: Text('Antes del tratamiento (Basal)', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'evolution_control', child: Text('Control evolutivo / En tratamiento', overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'after_treatment', child: Text('Posterior al tratamiento (Final)', overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (val) => setState(() => _evolutionStage = val),
                    ),
                    const SizedBox(height: 14),
                  ],
                  // Título
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Título del estudio o imagen *',
                      hintText: 'Ej: RX Tórax PA, Lesión eritematosa antebrazo...',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese un título' : null,
                  ),
                  const SizedBox(height: 14),
                  // Descripción
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Observaciones / Hallazgos Clínicos',
                      hintText: 'Describa los hallazgos o notas de evolución...',
                      prefixIcon: Icon(Icons.notes),
                    ),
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
                        onPressed: () {
                          if (!hasSelection) {
                            setState(() => _errorMessage = 'Debe seleccionar un archivo para subir.');
                            return;
                          }
                          if (_formKey.currentState?.validate() == true) {
                            Navigator.pop(
                              context,
                              MediaUploadResult(
                                bytes: _fileBytes,
                                filePath: _filePath,
                                filename: _filename!,
                                category: _category,
                                title: _titleController.text.trim(),
                                description: _descriptionController.text.trim(),
                                evolutionStage: _evolutionStage,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.cloud_upload, size: 18),
                        label: const Text('Subir Archivo'),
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

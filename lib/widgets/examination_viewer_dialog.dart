import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/examination.dart';
import '../models/patient_media.dart';
import '../services/patient_media_service.dart';
import 'patient_media_viewer_dialog.dart';

class ExaminationViewerDialog extends StatefulWidget {
  final int patientId;
  final Examination examination;
  final Function(PatientMedia)? onFileAdded;
  final Function(int)? onFileDeleted;

  const ExaminationViewerDialog({
    super.key,
    required this.patientId,
    required this.examination,
    this.onFileAdded,
    this.onFileDeleted,
  });

  @override
  State<ExaminationViewerDialog> createState() => _ExaminationViewerDialogState();
}

class _ExaminationViewerDialogState extends State<ExaminationViewerDialog> {
  final PatientMediaService _mediaService = PatientMediaService();
  late List<PatientMedia> _files;
  bool _uploadingFile = false;

  @override
  void initState() {
    super.initState();
    _files = List.from(widget.examination.files);
  }

  Future<void> _addAttachment() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
      );

      if (file != null) {
        final bytes = await file.readAsBytes();
        setState(() => _uploadingFile = true);

        final titleController = TextEditingController(text: file.name.split('.').first);
        try {
          if (!mounted) return;

          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Adjuntar Reporte Adicional'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Archivo: ${file.name}'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Título o Descripción del reporte'),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Adjuntar'),
                ),
              ],
            ),
          );

          if (confirmed == true && mounted) {
            // Upload via ExaminationService / PatientMediaService
            final uploaded = await _mediaService.upload(
              widget.patientId,
              bytes: bytes,
              filename: file.name,
              category: 'examination',
              title: titleController.text.trim(),
            );

            setState(() {
              _files.add(uploaded);
            });
            widget.onFileAdded?.call(uploaded);
          }
        } finally {
          titleController.dispose();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al adjuntar archivo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingFile = false);
    }
  }

  void _openImageInspection(PatientMedia media) {
    showDialog(
      context: context,
      builder: (ctx) => PatientMediaViewerDialog(
        patientId: widget.patientId,
        media: media,
      ),
    );
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFFDCFCE7);
      case 'pending':
        return const Color(0xFFFEF3C7);
      case 'reviewed':
        return const Color(0xFFE0E7FF);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF166534);
      case 'pending':
        return const Color(0xFFB45309);
      case 'reviewed':
        return const Color(0xFF3730A3);
      default:
        return AppTheme.brandText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final exam = widget.examination;
    final dateStr = exam.examinedAt != null
        ? DateFormat('dd/MM/yyyy').format(exam.examinedAt!)
        : 'Sin fecha registrada';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800, maxHeight: 750),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFF0F172A),
                borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.biotech, color: Color(0xFF38BDF8), size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${exam.prettyType} · Realizado el: $dateStr',
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusBgColor(exam.status),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      exam.prettyStatus,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _getStatusTextColor(exam.status),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Lab & Metadata Row
                    if (exam.laboratoryName != null && exam.laboratoryName!.isNotEmpty) ...[
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Icon(Icons.business, size: 18, color: AppTheme.brandPrimaryLight),
                          const SizedBox(width: 8),
                          const Text(
                            'Centro Emisor / Laboratorio: ',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(exam.laboratoryName!, style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    // Findings
                    const Text(
                      'HALLAZGOS CLÍNICOS / VALORES OBTENIDOS:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.brandSecondary,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        (exam.findings != null && exam.findings!.isNotEmpty)
                            ? exam.findings!
                            : 'No se redactaron hallazgos textuales para este estudio.',
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppTheme.brandText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Attached Files Section
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.attachment, size: 20, color: AppTheme.brandPrimary),
                            const SizedBox(width: 8),
                            Text(
                              'Documentos y Reportes Adjuntos (${_files.length})',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: _uploadingFile ? null : _addAttachment,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Adjuntar Archivo'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.brandPrimary,
                            side: const BorderSide(color: AppTheme.brandPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_files.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Center(
                          child: Text(
                            'No hay documentos PDF ni imágenes adjuntas a este examen.',
                            style: TextStyle(color: AppTheme.brandTextSecondary, fontSize: 13),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _files.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 8),
                        itemBuilder: (ctx, index) {
                          final file = _files[index];
                          final isPdf = file.filename.toLowerCase().endsWith('.pdf') ||
                              file.mimeType?.contains('pdf') == true;

                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isPdf ? const Color(0xFFFEE2E2) : const Color(0xFFE0F2FE),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    isPdf ? Icons.picture_as_pdf : Icons.image,
                                    color: isPdf ? const Color(0xFFDC2626) : const Color(0xFF0284C7),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        file.title ?? file.filename,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                      Text(
                                        '${file.filename} · ${file.humanSize ?? ''}',
                                        style: const TextStyle(color: AppTheme.brandSecondary, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                if (file.isImage)
                                  ElevatedButton.icon(
                                    onPressed: () => _openImageInspection(file),
                                    icon: const Icon(Icons.zoom_in, size: 16),
                                    label: const Text('Inspeccionar'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF1F5F9),
                                      foregroundColor: AppTheme.brandPrimary,
                                      elevation: 0,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

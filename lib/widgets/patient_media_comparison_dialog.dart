import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/patient_media.dart';
import '../services/patient_media_service.dart';

class PatientMediaComparisonDialog extends StatefulWidget {
  final int patientId;
  final List<PatientMedia> availableMedia;
  final PatientMedia? initialBefore;
  final PatientMedia? initialAfter;

  const PatientMediaComparisonDialog({
    super.key,
    required this.patientId,
    required this.availableMedia,
    this.initialBefore,
    this.initialAfter,
  });

  @override
  State<PatientMediaComparisonDialog> createState() => _PatientMediaComparisonDialogState();
}

class _PatientMediaComparisonDialogState extends State<PatientMediaComparisonDialog> {
  final PatientMediaService _service = PatientMediaService();

  PatientMedia? _beforeMedia;
  PatientMedia? _afterMedia;

  Uint8List? _beforeBytes;
  Uint8List? _afterBytes;
  bool _loadingBefore = false;
  bool _loadingAfter = false;

  @override
  void initState() {
    super.initState();
    final images = widget.availableMedia.where((m) => m.isImage).toList();

    _beforeMedia = widget.initialBefore ??
        images.where((m) => m.isBeforeTreatment).firstOrNull ??
        images.firstOrNull;

    _afterMedia = widget.initialAfter ??
        images.where((m) => m.isAfterTreatment || m.isEvolutionControl).firstOrNull ??
        (images.length > 1 ? images[1] : null);

    if (_beforeMedia != null) _loadBeforeBytes(_beforeMedia!);
    if (_afterMedia != null) _loadAfterBytes(_afterMedia!);
  }

  Future<void> _loadBeforeBytes(PatientMedia media) async {
    setState(() => _loadingBefore = true);
    try {
      final data = await _service.downloadBytes(widget.patientId, media.id);
      if (mounted) setState(() => _beforeBytes = data);
    } catch (_) {} finally {
      if (mounted) setState(() => _loadingBefore = false);
    }
  }

  Future<void> _loadAfterBytes(PatientMedia media) async {
    setState(() => _loadingAfter = true);
    try {
      final data = await _service.downloadBytes(widget.patientId, media.id);
      if (mounted) setState(() => _afterBytes = data);
    } catch (_) {} finally {
      if (mounted) setState(() => _loadingAfter = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.availableMedia.where((m) => m.isImage).toList();

    return Dialog(
      backgroundColor: const Color(0xFF0F172A),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200, maxHeight: 850),
        child: Column(
          children: [
            // Top Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              color: const Color(0xFF1E293B),
              child: Row(
                children: [
                  const Icon(Icons.compare, color: Color(0xFF38BDF8), size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'COMPARATIVA CLÍNICA EVOLUTIVA',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          'Evaluación de respuesta a tratamiento terapéutico / dermatológico',
                          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Comparison Panels
            Expanded(
              child: Row(
                children: [
                  // Left side: BEFORE
                  Expanded(
                    child: _buildComparisonSide(
                      sideTitle: 'ANTES DEL TRATAMIENTO (BASAL)',
                      sideColor: const Color(0xFFE11D48),
                      selectedMedia: _beforeMedia,
                      bytes: _beforeBytes,
                      loading: _loadingBefore,
                      availableImages: images,
                      onSelect: (media) {
                        setState(() => _beforeMedia = media);
                        _loadBeforeBytes(media);
                      },
                    ),
                  ),
                  Container(width: 2, color: const Color(0xFF334155)),
                  // Right side: AFTER
                  Expanded(
                    child: _buildComparisonSide(
                      sideTitle: 'POSTERIOR AL TRATAMIENTO / CONTROL',
                      sideColor: const Color(0xFF16A34A),
                      selectedMedia: _afterMedia,
                      bytes: _afterBytes,
                      loading: _loadingAfter,
                      availableImages: images,
                      onSelect: (media) {
                        setState(() => _afterMedia = media);
                        _loadAfterBytes(media);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonSide({
    required String sideTitle,
    required Color sideColor,
    required PatientMedia? selectedMedia,
    required Uint8List? bytes,
    required bool loading,
    required List<PatientMedia> availableImages,
    required Function(PatientMedia) onSelect,
  }) {
    final dateStr = selectedMedia?.createdAt != null
        ? DateFormat('dd/MM/yyyy').format(selectedMedia!.createdAt!)
        : '--/--/----';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Selector & Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: sideColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: sideColor),
                ),
                child: Text(
                  sideTitle,
                  style: TextStyle(color: sideColor, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
              const Spacer(),
              DropdownButton<int>(
                value: selectedMedia?.id,
                dropdownColor: const Color(0xFF1E293B),
                style: const TextStyle(color: Colors.white, fontSize: 13),
                underline: const SizedBox(),
                hint: const Text('Seleccionar imagen', style: TextStyle(color: Colors.white70)),
                items: availableImages.map((img) {
                  return DropdownMenuItem<int>(
                    value: img.id,
                    child: Text(
                      '${img.title ?? img.filename} (${img.prettyEvolutionStage.isNotEmpty ? img.prettyEvolutionStage : img.prettyCategory})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (id) {
                  if (id != null) {
                    final item = availableImages.firstWhere((m) => m.id == id);
                    onSelect(item);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Image Viewer Area
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: loading
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : bytes == null
                      ? const Center(
                          child: Text(
                            'Seleccione una fotografía para comparar',
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: InteractiveViewer(
                            minScale: 0.5,
                            maxScale: 5.0,
                            child: Center(
                              child: Image.memory(
                                bytes,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
            ),
          ),
          const SizedBox(height: 12),
          // Notes Footer
          if (selectedMedia != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        selectedMedia.title ?? selectedMedia.filename,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const Spacer(),
                      Text('Fecha: $dateStr', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                    ],
                  ),
                  if (selectedMedia.description != null && selectedMedia.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      selectedMedia.description!,
                      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

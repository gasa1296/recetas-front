import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/theme.dart';
import '../models/patient_media.dart';
import '../services/patient_media_service.dart';

class PatientMediaViewerDialog extends StatefulWidget {
  final int patientId;
  final PatientMedia media;

  const PatientMediaViewerDialog({
    super.key,
    required this.patientId,
    required this.media,
  });

  @override
  State<PatientMediaViewerDialog> createState() => _PatientMediaViewerDialogState();
}

class _PatientMediaViewerDialogState extends State<PatientMediaViewerDialog> {
  final PatientMediaService _service = PatientMediaService();
  final TransformationController _transformController = TransformationController();

  Uint8List? _bytes;
  bool _loading = true;
  String _errorMessage = '';
  bool _invertColors = false;

  @override
  void initState() {
    super.initState();
    _loadFileBytes();
  }

  Future<void> _loadFileBytes() async {
    try {
      final data = await _service.downloadBytes(widget.patientId, widget.media.id);
      if (mounted) {
        setState(() {
          _bytes = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'No fue posible cargar el contenido binario: $e';
          _loading = false;
        });
      }
    }
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.media;
    final dateStr = media.createdAt != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(media.createdAt!)
        : 'Fecha no disponible';

    return Dialog(
      backgroundColor: Colors.black.withValues(alpha: 0.95),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100, maxHeight: 850),
        child: Column(
          children: [
            // Top Toolbar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: const Color(0xFF0F172A),
              child: Row(
                children: [
                  Icon(
                    media.isRx
                        ? Icons.medical_information
                        : (media.isVideo ? Icons.videocam : Icons.photo),
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          media.title ?? media.filename,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${media.prettyCategory} · $dateStr · ${media.humanSize ?? ''}',
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (media.isImage) ...[
                    IconButton(
                      tooltip: _invertColors ? 'Vista normal' : 'Invertir contraste (Negativo RX)',
                      icon: Icon(
                        _invertColors ? Icons.wb_sunny : Icons.nightlight_round,
                        color: _invertColors ? Colors.amber : Colors.white70,
                      ),
                      onPressed: () => setState(() => _invertColors = !_invertColors),
                    ),
                    IconButton(
                      tooltip: 'Restablecer zoom',
                      icon: const Icon(Icons.zoom_out_map, color: Colors.white70),
                      onPressed: _resetZoom,
                    ),
                  ],
                  IconButton(
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Viewer Content Area
            Expanded(
              child: Row(
                children: [
                  // Main visual display
                  Expanded(
                    flex: 3,
                    child: Container(
                      color: Colors.black,
                      child: _loading
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(color: Colors.white),
                                  SizedBox(height: 12),
                                  Text(
                                    'Cargando archivo de alta resolución...',
                                    style: TextStyle(color: Colors.white70, fontSize: 13),
                                  ),
                                ],
                              ),
                            )
                          : _errorMessage.isNotEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      _errorMessage,
                                      style: const TextStyle(color: AppTheme.brandError),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                )
                              : _bytes == null
                                  ? const Center(
                                      child: Text('Sin datos disponibles', style: TextStyle(color: Colors.white70)),
                                    )
                                  : media.isImage
                                      ? ClipRect(
                                          child: InteractiveViewer(
                                            transformationController: _transformController,
                                            minScale: 0.5,
                                            maxScale: 6.0,
                                            boundaryMargin: const EdgeInsets.all(100),
                                            child: Center(
                                              child: ColorFiltered(
                                                colorFilter: _invertColors
                                                    ? const ColorFilter.matrix([
                                                        -1, 0, 0, 0, 255, //
                                                        0, -1, 0, 0, 255, //
                                                        0, 0, -1, 0, 255, //
                                                        0, 0, 0, 1, 0, //
                                                      ])
                                                    : const ColorFilter.mode(
                                                        Colors.transparent,
                                                        BlendMode.dst,
                                                      ),
                                                child: Image.memory(
                                                  _bytes!,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      : Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.video_collection_outlined, size: 72, color: Colors.white54),
                                              const SizedBox(height: 16),
                                              Text(
                                                media.filename,
                                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'Archivo de video registrado (${media.humanSize ?? ''})',
                                                style: const TextStyle(color: Colors.white70),
                                              ),
                                            ],
                                          ),
                                        ),
                    ),
                  ),
                  // Metadata sidebar
                  Container(
                    width: 320,
                    color: const Color(0xFF1E293B),
                    padding: const EdgeInsets.all(20),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'INFORMACIÓN CLÍNICA',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF38BDF8),
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDetailRow('Categoría:', media.prettyCategory),
                          if (media.evolutionStage != null) ...[
                            const SizedBox(height: 10),
                            _buildDetailRow('Etapa Evolutiva:', media.prettyEvolutionStage),
                          ],
                          const SizedBox(height: 10),
                          _buildDetailRow('Fecha de registro:', dateStr),
                          const SizedBox(height: 10),
                          _buildDetailRow('Formato / MIME:', media.mimeType ?? 'Desconocido'),
                          const SizedBox(height: 10),
                          _buildDetailRow('Tamaño de archivo:', media.humanSize ?? 'N/A'),
                          const SizedBox(height: 20),
                          const Divider(color: Color(0xFF334155)),
                          const SizedBox(height: 12),
                          const Text(
                            'Observaciones del Médico:',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              (media.description != null && media.description!.isNotEmpty)
                                  ? media.description!
                                  : 'Sin observaciones adicionales.',
                              style: const TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (media.isImage)
                            const Text(
                              '💡 Consejo: Use pellizco en pantalla táctil o rueda del ratón para ampliar y evaluar detalles en alta definición.',
                              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, height: 1.4),
                            ),
                        ],
                      ),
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

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }
}

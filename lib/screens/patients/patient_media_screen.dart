import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/patient.dart';
import '../../models/patient_media.dart';
import '../../providers/patient_media_provider.dart';
import '../../services/patient_media_service.dart';
import '../../services/patient_service.dart';
import '../../widgets/patient_media_comparison_dialog.dart';
import '../../widgets/patient_media_upload_dialog.dart';
import '../../widgets/patient_media_viewer_dialog.dart';

class PatientMediaScreen extends StatefulWidget {
  final int? initialPatientId;

  const PatientMediaScreen({
    super.key,
    this.initialPatientId,
  });

  @override
  State<PatientMediaScreen> createState() => _PatientMediaScreenState();
}

class _PatientMediaScreenState extends State<PatientMediaScreen> {
  final PatientService _patientService = PatientService();
  final PatientMediaService _mediaService = PatientMediaService();

  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _loadingPatients = true;
  final Map<int, Uint8List> _thumbnailCache = {};

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    try {
      final paged = await _patientService.list();
      if (mounted) {
        setState(() {
          _patients = paged.items;
          _loadingPatients = false;

          if (widget.initialPatientId != null) {
            _selectedPatient = _patients.where((p) => p.id == widget.initialPatientId).firstOrNull;
          }
          if (_selectedPatient == null && _patients.isNotEmpty) {
            _selectedPatient = _patients.first;
          }
        });

        if (_selectedPatient != null) {
          context.read<PatientMediaProvider>().setPatient(_selectedPatient!.id!);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingPatients = false);
      }
    }
  }

  Future<void> _openUploadModal() async {
    if (_selectedPatient == null) return;

    final result = await showDialog<MediaUploadResult>(
      context: context,
      builder: (ctx) => PatientMediaUploadDialog(patientId: _selectedPatient!.id!),
    );

    if (result != null && mounted) {
      final provider = context.read<PatientMediaProvider>();
      try {
        await provider.uploadMedia(
          bytes: result.bytes,
          filename: result.filename,
          category: result.category,
          title: result.title,
          description: result.description,
          evolutionStage: result.evolutionStage,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Archivo clínico subido con éxito!'),
              backgroundColor: Color(0xFF166534),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al subir archivo: $e')),
          );
        }
      }
    }
  }

  void _openViewerModal(PatientMedia media) {
    if (_selectedPatient == null) return;
    showDialog(
      context: context,
      builder: (ctx) => PatientMediaViewerDialog(
        patientId: _selectedPatient!.id!,
        media: media,
      ),
    );
  }

  void _openComparisonModal(List<PatientMedia> availableMedia) {
    if (_selectedPatient == null) return;
    showDialog(
      context: context,
      builder: (ctx) => PatientMediaComparisonDialog(
        patientId: _selectedPatient!.id!,
        availableMedia: availableMedia,
      ),
    );
  }

  Future<void> _deleteMedia(PatientMedia media) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Archivo Clínico'),
        content: Text('¿Está seguro de que desea eliminar permanentemente "${media.title ?? media.filename}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.brandError, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<PatientMediaProvider>().removeMedia(media.id);
      _thumbnailCache.remove(media.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Archivo clínico eliminado.')),
        );
      }
    }
  }

  Future<Uint8List?> _getThumbnailBytes(PatientMedia media) async {
    if (!media.isImage || _selectedPatient == null) return null;
    if (_thumbnailCache.containsKey(media.id)) {
      return _thumbnailCache[media.id];
    }
    try {
      final bytes = await _mediaService.downloadBytes(_selectedPatient!.id!, media.id);
      _thumbnailCache[media.id] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Color _getCategoryBadgeColor(String category) {
    switch (category) {
      case 'rx':
        return const Color(0xFF0284C7);
      case 'skin_lesion':
        return const Color(0xFFD97706);
      case 'procedure_video':
        return const Color(0xFF9333EA);
      case 'clinical_photo':
        return const Color(0xFF0D9488);
      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PatientMediaProvider>();

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(provider),
                const SizedBox(height: 16),
                _buildFilterChips(provider),
                const SizedBox(height: 20),
                if (provider.loading && provider.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.items.isEmpty)
                  _buildEmptyState()
                else
                  _buildMediaGrid(provider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(PatientMediaProvider provider) {
    final imagesCount = provider.items.where((m) => m.isImage).length;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EXPEDIENTE MULTIMEDIA',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.brandSecondary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Fotografías, RX y Videos Clínicos',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                  ),
                ],
              ),
              Row(
                children: [
                  if (imagesCount >= 2)
                    OutlinedButton.icon(
                      onPressed: () => _openComparisonModal(provider.items),
                      icon: const Icon(Icons.compare, size: 18),
                      label: const Text('Antes y Después'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.brandPrimary,
                        side: const BorderSide(color: AppTheme.brandPrimary),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _selectedPatient != null ? _openUploadModal : null,
                    icon: const Icon(Icons.cloud_upload, size: 18),
                    label: const Text('Cargar Archivo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.brandPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),
          // Patient selector and quick stats
          Row(
            children: [
              const Icon(Icons.person_pin, color: AppTheme.brandPrimaryLight, size: 22),
              const SizedBox(width: 10),
              const Text('Paciente:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(width: 12),
              if (_loadingPatients)
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              else
                DropdownButton<int>(
                  value: _selectedPatient?.id,
                  items: _patients.map((p) {
                    return DropdownMenuItem<int>(
                      value: p.id,
                      child: Text('${p.firstName} ${p.lastName} (${p.identification})'),
                    );
                  }).toList(),
                  onChanged: (id) {
                    if (id != null) {
                      final p = _patients.firstWhere((pat) => pat.id == id);
                      setState(() {
                        _selectedPatient = p;
                        _thumbnailCache.clear();
                      });
                      provider.setPatient(p.id!);
                    }
                  },
                ),
              const Spacer(),
              _buildStatBadge('RX', provider.totalRx, const Color(0xFF0284C7)),
              const SizedBox(width: 8),
              _buildStatBadge('Lesiones', provider.totalSkinLesions, const Color(0xFFD97706)),
              const SizedBox(width: 8),
              _buildStatBadge('Videos', provider.totalVideos, const Color(0xFF9333EA)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Widget _buildFilterChips(PatientMediaProvider provider) {
    final categories = [
      {'label': 'Todos los archivos', 'value': null},
      {'label': 'Rayos X (RX)', 'value': 'rx'},
      {'label': 'Lesiones en Piel', 'value': 'skin_lesion'},
      {'label': 'Fotos Clínicas', 'value': 'clinical_photo'},
      {'label': 'Videos de Procedimiento', 'value': 'procedure_video'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((c) {
          final isSelected = provider.categoryFilter == c['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(c['label'] as String),
              selected: isSelected,
              onSelected: (_) => provider.setCategoryFilter(c['value']),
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

  Widget _buildMediaGrid(PatientMediaProvider provider) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 340,
        mainAxisExtent: 310,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: provider.items.length,
      itemBuilder: (ctx, index) {
        final media = provider.items[index];
        return _buildMediaCard(media);
      },
    );
  }

  Widget _buildMediaCard(PatientMedia media) {
    final dateStr = media.createdAt != null ? DateFormat('dd/MM/yyyy').format(media.createdAt!) : '--/--/----';
    final badgeColor = _getCategoryBadgeColor(media.category);

    return Container(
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
          // Thumbnail Header
          Expanded(
            child: InkWell(
              onTap: () => _openViewerModal(media),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    ),
                    child: media.isImage
                        ? FutureBuilder<Uint8List?>(
                            future: _getThumbnailBytes(media),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54));
                              }
                              if (snapshot.hasData && snapshot.data != null) {
                                return ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                  child: Image.memory(
                                    snapshot.data!,
                                    fit: BoxFit.cover,
                                  ),
                                );
                              }
                              return const Center(child: Icon(Icons.broken_image, color: Colors.white30, size: 40));
                            },
                          )
                        : const Center(
                            child: Icon(Icons.play_circle_fill, size: 54, color: Colors.white70),
                          ),
                  ),
                  // Category badge overlay
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        media.prettyCategory,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
                      ),
                    ),
                  ),
                  // Evolution stage tag overlay
                  if (media.evolutionStage != null)
                    Positioned(
                      bottom: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          media.prettyEvolutionStage,
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Info Body
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        media.title ?? media.filename,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.brandError),
                      tooltip: 'Eliminar',
                      onPressed: () => _deleteMedia(media),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(dateStr, style: const TextStyle(fontSize: 11, color: AppTheme.brandSecondary)),
                    const Spacer(),
                    Text(media.humanSize ?? '', style: const TextStyle(fontSize: 11, color: AppTheme.brandSecondary)),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openViewerModal(media),
                    icon: const Icon(Icons.zoom_in, size: 16),
                    label: const Text('Inspeccionar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      foregroundColor: AppTheme.brandPrimary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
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
          const Icon(Icons.photo_library_outlined, size: 54, color: AppTheme.brandSecondary),
          const SizedBox(height: 16),
          const Text(
            'Sin archivos multimedia registrados',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.brandText),
          ),
          const SizedBox(height: 6),
          const Text(
            'No se encontraron radiografías, fotos de lesiones o videos para este paciente con los filtros seleccionados.',
            style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _selectedPatient != null ? _openUploadModal : null,
            icon: const Icon(Icons.cloud_upload, size: 18),
            label: const Text('Subir Primer Archivo'),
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

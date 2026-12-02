import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../services/auth_storage.dart';

class SignatureResult {
  final String signature;
  final bool saveToProfile;

  const SignatureResult({
    required this.signature,
    this.saveToProfile = false,
  });
}

class SignaturePadDialog extends StatefulWidget {
  final String title;
  final String description;
  final String? initialSavedSignature;
  final bool isProfileSaveOnly;

  const SignaturePadDialog({
    super.key,
    this.title = 'Emitir y Firmar Récipe',
    this.description = 'Seleccione su firma guardada o trace una nueva para estamparla y sellar el documento.',
    this.initialSavedSignature,
    this.isProfileSaveOnly = false,
  });

  @override
  State<SignaturePadDialog> createState() => _SignaturePadDialogState();
}

class _SignaturePadDialogState extends State<SignaturePadDialog> {
  final _DrawingPointsNotifier _drawingNotifier = _DrawingPointsNotifier();
  final ValueNotifier<bool> _hasDrawnNotifier = ValueNotifier<bool>(false);
  final TextEditingController _pinController = TextEditingController();
  bool _submitting = false;
  late int _modeIndex; // 0 = Guardada, 1 = Trazar nueva
  late bool _saveToProfile;
  String? _configuredPin;
  String _pinError = '';

  @override
  void initState() {
    super.initState();
    final hasSaved = widget.initialSavedSignature != null && widget.initialSavedSignature!.trim().isNotEmpty;
    if (widget.isProfileSaveOnly) {
      _modeIndex = 1;
      _saveToProfile = true;
    } else {
      _modeIndex = hasSaved ? 0 : 1;
      _saveToProfile = true;
      _loadConfiguredPin();
    }
  }

  Future<void> _loadConfiguredPin() async {
    final pin = await SecureAuthStorage().getSignaturePin();
    if (mounted) {
      setState(() => _configuredPin = pin);
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    _drawingNotifier.dispose();
    _hasDrawnNotifier.dispose();
    super.dispose();
  }

  void _clear() {
    _drawingNotifier.clear();
    _hasDrawnNotifier.value = false;
  }

  Uint8List? _safeDecodeBase64(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      String clean = raw.trim();
      if (clean.contains(',')) {
        clean = clean.split(',').last;
      }
      return base64Decode(clean);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _exportSignatureAsBase64() async {
    final points = _drawingNotifier.points;
    if (points.where((p) => p != null).length < 5) {
      return null;
    }

    final recorder = ui.PictureRecorder();
    const width = 400.0;
    const height = 200.0;
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));

    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(const Rect.fromLTWH(0, 0, width, height), bgPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF0F2B4A)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, linePaint);
      }
    }

    final picture = recorder.endRecording();
    final img = await picture.toImage(width.toInt(), height.toInt());
    picture.dispose();
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    if (byteData == null) return null;

    return base64Encode(byteData.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final hasSaved = widget.initialSavedSignature != null && widget.initialSavedSignature!.trim().isNotEmpty;
    final savedBytes = hasSaved ? _safeDecodeBase64(widget.initialSavedSignature) : null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.brandPrimary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.draw_rounded, color: AppTheme.brandPrimary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isProfileSaveOnly ? 'Registrar Firma Médica' : widget.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.brandText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.isProfileSaveOnly
                              ? 'Trace su firma manuscrita para guardarla en su perfil.'
                              : widget.description,
                          style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Segmented Selector if Saved Signature exists and not in save-only mode
              if (hasSaved && !widget.isProfileSaveOnly) ...[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _modeIndex = 0),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _modeIndex == 0 ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: _modeIndex == 0
                                  ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.bookmark_added_rounded,
                                  size: 16,
                                  color: _modeIndex == 0 ? AppTheme.brandPrimary : Colors.grey.shade600,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Usar Firma Guardada',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: _modeIndex == 0 ? FontWeight.bold : FontWeight.normal,
                                    color: _modeIndex == 0 ? AppTheme.brandPrimary : Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _modeIndex = 1),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _modeIndex == 1 ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: _modeIndex == 1
                                  ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.gesture_rounded,
                                  size: 16,
                                  color: _modeIndex == 1 ? AppTheme.brandPrimary : Colors.grey.shade600,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Trazar Nueva Firma',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: _modeIndex == 1 ? FontWeight.bold : FontWeight.normal,
                                    color: _modeIndex == 1 ? AppTheme.brandPrimary : Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Content according to mode
              if (_modeIndex == 0 && hasSaved && !widget.isProfileSaveOnly) ...[
                // Saved signature preview
                Container(
                  width: double.infinity,
                  height: 190,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (savedBytes != null)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Image.memory(
                            savedBytes,
                            fit: BoxFit.contain,
                          ),
                        )
                      else
                        const Text(
                          'No se pudo previsualizar la firma guardada.',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF86EFAC)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF15803D)),
                              SizedBox(width: 4),
                              Text(
                                'Firma Guardada',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF15803D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Esta firma registrada en su perfil profesional se estampará automáticamente en el documento.',
                  style: TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary),
                  textAlign: TextAlign.center,
                ),
                if (_configuredPin != null && _configuredPin!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: 'PIN de seguridad de firma',
                      hintText: 'Ingrese su PIN configurado',
                      errorText: _pinError.isEmpty ? null : _pinError,
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                  ),
                ],
              ] else ...[
                // Drawing Canvas
                Container(
                  width: double.infinity,
                  height: 190,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          onPanStart: (details) {
                            _drawingNotifier.add(details.localPosition);
                            if (!_hasDrawnNotifier.value && _drawingNotifier.hasDrawn) {
                              _hasDrawnNotifier.value = true;
                            }
                          },
                          onPanUpdate: (details) {
                            _drawingNotifier.add(details.localPosition);
                            if (!_hasDrawnNotifier.value && _drawingNotifier.hasDrawn) {
                              _hasDrawnNotifier.value = true;
                            }
                          },
                          onPanEnd: (details) {
                            _drawingNotifier.add(null);
                          },
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _SignaturePainter(notifier: _drawingNotifier),
                              size: Size.infinite,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: ValueListenableBuilder<bool>(
                          valueListenable: _hasDrawnNotifier,
                          builder: (context, hasDrawn, _) {
                            if (hasDrawn) return const SizedBox.shrink();
                            return const IgnorePointer(
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.draw, color: Color(0xFFCBD5E1), size: 32),
                                    SizedBox(height: 4),
                                    Text(
                                      'Trace su firma manuscrita aquí',
                                      style: TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 14,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: ValueListenableBuilder<bool>(
                          valueListenable: _hasDrawnNotifier,
                          builder: (context, hasDrawn, _) {
                            return TextButton.icon(
                              onPressed: hasDrawn ? _clear : null,
                              icon: const Icon(Icons.refresh, size: 16),
                              label: const Text('Limpiar', style: TextStyle(fontSize: 12)),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.grey.shade700,
                                backgroundColor: Colors.grey.shade100,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Checkbox to save to profile
                if (!widget.isProfileSaveOnly)
                  InkWell(
                    onTap: () => setState(() => _saveToProfile = !_saveToProfile),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _saveToProfile,
                              onChanged: (v) => setState(() => _saveToProfile = v ?? false),
                              activeColor: AppTheme.brandPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasSaved
                                  ? 'Actualizar y guardar esta nueva firma en mi perfil profesional'
                                  : 'Guardar esta firma en mi perfil profesional para futuras recetas',
                              style: const TextStyle(fontSize: 12.5, color: AppTheme.brandText),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],

              const SizedBox(height: 18),

              // Action Buttons
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: _submitting ? null : () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  if (_modeIndex == 0 && hasSaved && !widget.isProfileSaveOnly)
                    ElevatedButton.icon(
                      onPressed: _submitting
                          ? null
                          : () {
                              if (_configuredPin != null &&
                                  _configuredPin!.isNotEmpty &&
                                  _pinController.text.trim() != _configuredPin) {
                                setState(() {
                                  _pinError = 'PIN incorrecto para autorizar la firma guardada.';
                                });
                                return;
                              }
                              Navigator.pop(
                                context,
                                SignatureResult(
                                  signature: widget.initialSavedSignature!,
                                  saveToProfile: false,
                                ),
                              );
                            },
                      icon: const Icon(Icons.verified, size: 18),
                      label: const Text('Usar Firma Guardada y Emitir'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.brandPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    )
                  else
                    ValueListenableBuilder<bool>(
                      valueListenable: _hasDrawnNotifier,
                      builder: (context, hasDrawn, _) {
                        return ElevatedButton.icon(
                          onPressed: (_submitting || !hasDrawn)
                              ? null
                              : () async {
                                  setState(() => _submitting = true);
                                  try {
                                    final base64Signature = await _exportSignatureAsBase64();
                                    if (base64Signature != null && context.mounted) {
                                      Navigator.pop(
                                        context,
                                        SignatureResult(
                                          signature: base64Signature,
                                          saveToProfile: _saveToProfile,
                                        ),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => _submitting = false);
                                    }
                                  }
                                },
                          icon: _submitting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Icon(
                                  widget.isProfileSaveOnly ? Icons.save_rounded : Icons.verified,
                                  size: 18,
                                ),
                          label: Text(
                            widget.isProfileSaveOnly ? 'Guardar Firma' : 'Firmar y Emitir',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.brandPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawingPointsNotifier extends ChangeNotifier {
  final List<Offset?> points = [];
  bool get hasDrawn => points.where((p) => p != null).length >= 5;

  void add(Offset? point) {
    points.add(point);
    notifyListeners();
  }

  void clear() {
    points.clear();
    notifyListeners();
  }
}

class _SignaturePainter extends CustomPainter {
  final _DrawingPointsNotifier notifier;

  _SignaturePainter({required this.notifier}) : super(repaint: notifier);

  @override
  void paint(Canvas canvas, Size size) {
    final points = notifier.points;
    final paint = Paint()
      ..color = const Color(0xFF0F2B4A)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}

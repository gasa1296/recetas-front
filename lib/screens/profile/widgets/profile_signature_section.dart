import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../config/theme.dart';

class ProfileSignatureSection extends StatelessWidget {
  final bool hasSavedSignature;
  final Uint8List? signatureBytes;
  final bool loading;
  final VoidCallback onDrawSignature;
  final VoidCallback onUploadSignature;
  final VoidCallback onDeleteSignature;

  const ProfileSignatureSection({
    super.key,
    required this.hasSavedSignature,
    required this.signatureBytes,
    required this.loading,
    required this.onDrawSignature,
    required this.onUploadSignature,
    required this.onDeleteSignature,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.draw_rounded, color: palette.primary, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Firma Médica Manuscrita',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.primary),
                ),
              ),
              if (hasSavedSignature)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: palette.successBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: palette.success.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 12, color: palette.success),
                      const SizedBox(width: 4),
                      Text(
                        'Activa',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: palette.success),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Firma gráfica que se estampará en las recetas emitidas.',
            style: TextStyle(fontSize: 12, color: palette.textSecondary),
          ),
          const SizedBox(height: 16),
          if (hasSavedSignature) ...[
            Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.border),
              ),
              child: Center(
                child: signatureBytes != null
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.memory(signatureBytes!, fit: BoxFit.contain),
                      )
                    : Text(
                        'Firma registrada (vista previa no disponible)',
                        style: TextStyle(fontSize: 11, color: palette.textSecondary),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: loading ? null : onDrawSignature,
                  icon: const Icon(Icons.edit, size: 15),
                  label: const Text('Trazar Nueva', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: loading ? null : onUploadSignature,
                  icon: const Icon(Icons.upload_file_rounded, size: 15),
                  label: const Text('Subir Imagen', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                TextButton.icon(
                  onPressed: loading ? null : onDeleteSignature,
                  icon: Icon(Icons.delete_outline, size: 15, color: palette.error),
                  label: Text('Eliminar', style: TextStyle(fontSize: 12, color: palette.error)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                children: [
                  Icon(Icons.history_edu_rounded, size: 36, color: palette.textSecondary),
                  const SizedBox(height: 8),
                  Text(
                    'No tienes una firma guardada.',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: palette.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Regístrala una vez para estamparla automáticamente en tus recetas médicas.',
                    style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: loading ? null : onDrawSignature,
                        icon: const Icon(Icons.draw_rounded, size: 16),
                        label: const Text('Trazar Firma', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: loading ? null : onUploadSignature,
                        icon: const Icon(Icons.upload_file_rounded, size: 16),
                        label: const Text('Subir Imagen', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

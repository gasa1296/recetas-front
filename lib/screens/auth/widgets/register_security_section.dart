import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import 'register_section_card.dart';

class RegisterSecuritySection extends StatelessWidget {
  final String? savedSignature;
  final Uint8List? decodedSignature;
  final bool loading;
  final VoidCallback onDrawSignature;
  final VoidCallback onUploadSignature;
  final VoidCallback onClearSignature;

  const RegisterSecuritySection({
    super.key,
    required this.savedSignature,
    required this.decodedSignature,
    required this.loading,
    required this.onDrawSignature,
    required this.onUploadSignature,
    required this.onClearSignature,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return RegisterSectionCard(
      icon: Icons.draw_rounded,
      title: '3. Firma Médica Manuscrita (Opcional)',
      subtitle: 'Se estampará en los récipes emitidos. Si lo prefieres, puedes agregarla más tarde.',
      children: [
        if (savedSignature != null) ...[
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.border),
            ),
            child: Center(
              child: decodedSignature != null
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Image.memory(
                        decodedSignature!,
                        fit: BoxFit.contain,
                      ),
                    )
                  : Text('Firma registrada', style: TextStyle(color: palette.textSecondary)),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: loading ? null : onDrawSignature,
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Rehacer trazo'),
              ),
              OutlinedButton.icon(
                onPressed: loading ? null : onUploadSignature,
                icon: const Icon(Icons.upload_file, size: 16),
                label: const Text('Cargar otra imagen'),
              ),
              TextButton.icon(
                onPressed: onClearSignature,
                icon: Icon(Icons.delete_outline, size: 16, color: palette.error),
                label: Text('Quitar firma', style: TextStyle(color: palette.error)),
              ),
            ],
          ),
        ] else ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 520;
              final infoColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rúbrica para firma de recetas',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: palette.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Puedes trazarla con el mouse/pantalla táctil o cargar un archivo PNG transparente.',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              );

              final buttons = Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: loading ? null : onDrawSignature,
                    icon: const Icon(Icons.draw_rounded, size: 16),
                    label: const Text('Trazar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: loading ? null : onUploadSignature,
                    icon: const Icon(Icons.upload_file, size: 16),
                    label: const Text('Subir'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              );

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.border),
                ),
                child: isCompact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.history_edu_rounded, size: 28, color: palette.textSecondary),
                              const SizedBox(width: 12),
                              Expanded(child: infoColumn),
                            ],
                          ),
                          const SizedBox(height: 12),
                          buttons,
                        ],
                      )
                    : Row(
                        children: [
                          Icon(Icons.history_edu_rounded, size: 32, color: palette.textSecondary),
                          const SizedBox(width: 16),
                          Expanded(child: infoColumn),
                          const SizedBox(width: 12),
                          buttons,
                        ],
                      ),
              );
            },
          ),
        ],
      ],
    );
  }
}

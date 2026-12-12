import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../config/theme.dart';
import '../../../models/prescription.dart';

class PrescriptionStatusActionBanner extends StatelessWidget {
  final Prescription prescription;
  final VoidCallback onCopyVerificationLink;
  final VoidCallback onDownloadPdf;
  final VoidCallback onSharePdf;
  final VoidCallback onShareWhatsApp;
  final VoidCallback onRepeatPrescription;
  final VoidCallback onResendPrescription;
  final VoidCallback onNullPrescription;
  final VoidCallback onSignAndEmit;

  const PrescriptionStatusActionBanner({
    super.key,
    required this.prescription,
    required this.onCopyVerificationLink,
    required this.onDownloadPdf,
    required this.onSharePdf,
    required this.onShareWhatsApp,
    required this.onRepeatPrescription,
    required this.onResendPrescription,
    required this.onNullPrescription,
    required this.onSignAndEmit,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final p = prescription;

    if (p.isNulled) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.errorBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.error.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel, color: palette.error, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Receta Médica Anulada',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: palette.error),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Esta receta médica ha sido revocada por el facultativo emisor. Carece de validez legal y farmacéutica.',
                    style: TextStyle(fontSize: 13, color: palette.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (p.isExpired) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: palette.warningBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.warning.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event_busy_rounded, color: palette.warning, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Receta Médica Vencida',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.warning),
                  ),
                ),
                if (p.expiresAt != null)
                  Text(
                    'Expiró: ${p.expiresAt}',
                    style: TextStyle(fontSize: 12, color: palette.warning, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'El período de vigencia legal de esta receta ha concluido. Puede repetir el tratamiento para generar un nuevo récipe.',
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                ElevatedButton.icon(
                  onPressed: onRepeatPrescription,
                  icon: const Icon(Icons.repeat_rounded, size: 18),
                  label: const Text('Repetir tratamiento'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onDownloadPdf,
                  icon: const Icon(Icons.print, size: 18),
                  label: const Text('Ver / Imprimir PDF'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.primary,
                    side: BorderSide(color: palette.border),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (p.isActive || p.isPartiallyDispensed || p.isFullyDispensed) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: palette.successBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.success.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.verified, color: palette.success, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    p.isFullyDispensed
                        ? 'Récipe completamente dispensado'
                        : (p.isPartiallyDispensed ? 'Récipe parcialmente dispensado' : 'Récipe oficial emitido y firmado'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.success),
                  ),
                ),
                if (p.expiresAt != null)
                  Text(
                    'Expira: ${p.expiresAt}',
                    style: TextStyle(fontSize: 12, color: palette.success, fontWeight: FontWeight.w500),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                ElevatedButton.icon(
                  onPressed: onCopyVerificationLink,
                  icon: const Icon(Icons.qr_code_2, size: 18),
                  label: const Text('Copiar enlace QR de verificación'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onDownloadPdf,
                  icon: const Icon(Icons.print, size: 18),
                  label: const Text('Ver / Imprimir PDF'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.success,
                    side: BorderSide(color: palette.success.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onSharePdf,
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text('Compartir / Guardar PDF'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.accent,
                    side: BorderSide(color: palette.accent.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onShareWhatsApp,
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: const Text('Copiar para WhatsApp'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.success,
                    side: BorderSide(color: palette.success.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onRepeatPrescription,
                  icon: const Icon(Icons.repeat_rounded, size: 18),
                  label: const Text('Repetir tratamiento'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.primary,
                    side: BorderSide(color: palette.border),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                if (p.isActive) ...[
                  ElevatedButton.icon(
                    onPressed: onResendPrescription,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Reenviar al paciente'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onNullPrescription,
                    icon: Icon(Icons.block, size: 18, color: palette.error),
                    label: Text('Anular receta', style: TextStyle(color: palette.error)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.error,
                      side: BorderSide(color: palette.error.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    if (p.isDraft) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: palette.warningBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.warning.withValues(alpha: 0.4)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 600;
            final content = Row(
              children: [
                Icon(Icons.edit_note, color: palette.warning, size: 36),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Receta en modo Borrador',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.warning),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Esta receta aún no ha sido emitida formalmente. Puede modificarla o firmarla con su rúbrica para sellar el récipe oficial.',
                        style: TextStyle(fontSize: 13, color: palette.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            );

            final actions = Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => context.go('/prescriptions/${p.id}/edit'),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Editar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.warning,
                    side: BorderSide(color: palette.warning.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onSignAndEmit,
                  icon: const Icon(Icons.draw, size: 18),
                  label: const Text('Firmar y Emitir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            );

            if (isCompact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  content,
                  const SizedBox(height: 14),
                  actions,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: content),
                const SizedBox(width: 16),
                actions,
              ],
            );
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

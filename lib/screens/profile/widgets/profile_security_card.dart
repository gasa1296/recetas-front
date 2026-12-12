import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';

class ProfileSecurityCard extends StatelessWidget {
  final bool hasValidCertificate;
  final DateTime? certificateExpiresAt;
  final bool hasPin;
  final bool loading;
  final VoidCallback onConfigurePin;
  final VoidCallback onRemovePin;
  final VoidCallback onChangePassword;

  const ProfileSecurityCard({
    super.key,
    required this.hasValidCertificate,
    required this.certificateExpiresAt,
    required this.hasPin,
    required this.loading,
    required this.onConfigurePin,
    required this.onRemovePin,
    required this.onChangePassword,
  });

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(label, style: TextStyle(fontSize: 12, color: palette.textSecondary)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: palette.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final certColor = hasValidCertificate ? palette.success : palette.warning;
    final certBg = hasValidCertificate ? palette.successBg : palette.warningBg;
    final certTitle = hasValidCertificate
        ? 'Certificado Activo y Válido'
        : 'Certificado X.509 Pendiente o Vencido';
    final expiryText = certificateExpiresAt != null
        ? 'Vigencia hasta ${DateFormat('dd/MM/yyyy').format(certificateExpiresAt!)}'
        : (hasValidCertificate
            ? 'Todas las recetas emitidas son firmadas criptográficamente con algoritmo SHA-256 / RSA 2048 y selladas con timestamp.'
            : 'Requiere emisión o renovación de certificado PKI institucional para firma digital.');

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
              Icon(Icons.security, color: palette.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Firma Digital y Certificado X.509',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: certBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: certColor.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      hasValidCertificate ? Icons.check_circle : Icons.warning_amber_rounded,
                      size: 18,
                      color: certColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        certTitle,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: certColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  expiryText,
                  style: TextStyle(fontSize: 12, color: certColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(context, 'Estándar Criptográfico', 'X.509 v3 / PKCS#12'),
          _buildInfoRow(context, 'Algoritmo de Hash', 'SHA-256 with RSA'),
          _buildInfoRow(context, 'Emisor', 'Sistema CreaMed'),
          _buildInfoRow(context, 'Verificación', 'QR Público y Hash Criptográfico'),
          const Divider(height: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PIN Local de Firma Guardada',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: palette.primary),
              ),
              const SizedBox(height: 2),
              Text(
                'Solicita confirmación de PIN al emitir recetas médicas.',
                style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (hasPin)
                    TextButton(
                      onPressed: loading ? null : onRemovePin,
                      child: Text('Quitar PIN', style: TextStyle(color: palette.error)),
                    ),
                  OutlinedButton(
                    onPressed: loading ? null : onConfigurePin,
                    child: Text(hasPin ? 'Cambiar PIN' : 'Configurar PIN'),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contraseña de Acceso',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: palette.primary),
              ),
              const SizedBox(height: 2),
              Text(
                'Requiere contraseña actual y revoca sesiones anteriores.',
                style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: loading ? null : onChangePassword,
                icon: const Icon(Icons.lock_reset_rounded, size: 16),
                label: const Text('Cambiar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

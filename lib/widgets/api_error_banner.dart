import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../services/api_service.dart';

class ApiErrorBanner extends StatelessWidget {
  final dynamic error;
  final VoidCallback? onDismiss;
  final EdgeInsetsGeometry? margin;

  const ApiErrorBanner({
    super.key,
    required this.error,
    this.onDismiss,
    this.margin,
  });

  static void showSnackBar(BuildContext context, dynamic error) {
    if (error == null) return;
    final parsed = _ParsedError.from(error);
    if (parsed.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: parsed.isValidation ? 7 : 4),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  parsed.isValidation ? Icons.warning_amber_rounded : Icons.error_outline_rounded,
                  color: parsed.isValidation ? const Color(0xFFFBBF24) : const Color(0xFFF87171),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    parsed.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                  ),
                ),
                if (parsed.statusCode != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${parsed.statusCode}',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
              ],
            ),
            if (parsed.fields.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                'Campos incorrectos:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFCBD5E1)),
              ),
              const SizedBox(height: 4),
              ...parsed.fields.entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.bold)),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(fontSize: 12, color: Color(0xFFF1F5F9)),
                              children: [
                                TextSpan(
                                  text: '${entry.key}: ',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFDE68A)),
                                ),
                                TextSpan(text: entry.value.join(', ')),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ] else if (parsed.detail.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                parsed.detail,
                style: const TextStyle(fontSize: 12, color: Color(0xFFE2E8F0)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (error == null) return const SizedBox.shrink();

    final parsed = _ParsedError.from(error);
    if (parsed.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppTheme.brandError,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            parsed.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.brandError,
                            ),
                          ),
                        ),
                        if (parsed.statusCode != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.brandError.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'HTTP ${parsed.statusCode}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.brandError,
                              ),
                            ),
                          ),
                        if (onDismiss != null)
                          IconButton(
                            icon: const Icon(Icons.close, size: 16, color: AppTheme.brandSecondary),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: onDismiss,
                          ),
                      ],
                    ),
                    if (parsed.detail.isNotEmpty && parsed.fields.isEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        parsed.detail,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF7F1D1D)),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (parsed.fields.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFEE2E2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Campos incorrectos o requeridos:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF991B1B),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...parsed.fields.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              entry.key,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF991B1B),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                entry.value.join(', '),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF1E293B),
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ParsedError {
  final String title;
  final String detail;
  final int? statusCode;
  final bool isValidation;
  final Map<String, List<String>> fields;

  _ParsedError({
    required this.title,
    required this.detail,
    this.statusCode,
    required this.isValidation,
    required this.fields,
  });

  bool get isEmpty => title.isEmpty && detail.isEmpty && fields.isEmpty;

  factory _ParsedError.from(dynamic err) {
    if (err == null) {
      return _ParsedError(title: '', detail: '', isValidation: false, fields: {});
    }

    if (err is ApiException) {
      final isVal = err.isValidationError;
      final title = isVal
          ? 'Error de validación (validation_failed)'
          : (err.message.isNotEmpty ? err.message : 'Error en la solicitud');
      final detail = isVal ? '' : err.message;
      final fields = <String, List<String>>{};

      for (final e in err.fieldErrors.entries) {
        final label = ApiException.formatFieldName(e.key);
        fields[label] = e.value;
      }

      return _ParsedError(
        title: title,
        detail: detail,
        statusCode: err.statusCode,
        isValidation: isVal,
        fields: fields,
      );
    }

    final str = err.toString().trim();
    if (str.isEmpty) {
      return _ParsedError(title: '', detail: '', isValidation: false, fields: {});
    }

    // Si el texto proviene de ApiException.toString() o contiene validation_failed
    final isVal = str.toLowerCase().contains('validation_failed') ||
        str.toLowerCase().contains('campos incorrectos');

    if (isVal && str.contains('\n')) {
      final lines = str.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      final title = 'Error de validación (validation_failed)';
      final fields = <String, List<String>>{};
      final otherLines = <String>[];

      for (final line in lines) {
        if (line.startsWith('•') || line.startsWith('-')) {
          final clean = line.replaceFirst(RegExp(r'^[•\-]\s*'), '');
          final colonIdx = clean.indexOf(':');
          if (colonIdx != -1) {
            final fieldName = clean.substring(0, colonIdx).trim();
            final fieldMsg = clean.substring(colonIdx + 1).trim();
            fields.putIfAbsent(fieldName, () => []).add(fieldMsg);
          } else {
            otherLines.add(clean);
          }
        } else if (!line.toLowerCase().contains('validation_failed') &&
            !line.toLowerCase().contains('campos incorrectos')) {
          otherLines.add(line);
        }
      }

      return _ParsedError(
        title: title,
        detail: otherLines.join('\n'),
        statusCode: 422,
        isValidation: true,
        fields: fields,
      );
    }

    return _ParsedError(
      title: isVal ? 'Error de validación (validation_failed)' : str,
      detail: isVal ? str : '',
      isValidation: isVal,
      fields: {},
    );
  }
}

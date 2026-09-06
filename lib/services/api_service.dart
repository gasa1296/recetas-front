import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final http.Client _client = http.Client();
  static final StreamController<void> _unauthorizedController = StreamController<void>.broadcast();
  static Stream<void> get onUnauthorized => _unauthorizedController.stream;

  String? _token;

  Future<void> setToken(String? token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    if (token != null) {
      await prefs.setString('auth_token', token);
    } else {
      await prefs.remove('auth_token');
    }
  }

  Future<String?> loadToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Map<String, String> get _sanitizedHeaders {
    final sanitized = Map<String, String>.from(_headers);
    if (sanitized.containsKey('Authorization')) {
      sanitized['Authorization'] = 'Bearer [REDACTED]';
    }
    return sanitized;
  }

  String _sanitizeBody(dynamic body) {
    if (body == null) return '';
    if (body is Map<String, dynamic>) {
      final copy = Map<String, dynamic>.from(body);
      for (final key in ['password', 'password_confirmation', 'signature', 'saved_signature']) {
        if (copy.containsKey(key)) {
          copy[key] = '[REDACTED]';
        }
      }
      return json.encode(copy);
    }
    return json.encode(body);
  }

  Uri _uri(String path, [Map<String, String>? queryParams]) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? queryParams}) async {
    try {
      final uri = _uri(path, queryParams);
      if (kDebugMode) {
        debugPrint('ApiService GET -> $uri');
        debugPrint('Headers: $_sanitizedHeaders');
      }
      final response = await _client.get(uri, headers: _headers).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService GET <- ${response.statusCode} $uri');
      }
      return _handleResponse(response);
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('ApiService GET $path error: $e');
        debugPrint('$st');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body}) async {
    try {
      final uri = _uri(path);
      final bodyJson = json.encode(body);
      if (kDebugMode) {
        debugPrint('ApiService POST -> $uri');
        debugPrint('Headers: $_sanitizedHeaders');
        debugPrint('Request body: ${_sanitizeBody(body)}');
      }
      final response = await _client.post(uri, headers: _headers, body: bodyJson).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService POST <- ${response.statusCode} $uri');
      }
      return _handleResponse(response);
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('ApiService POST $path error: $e');
        debugPrint('$st');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) async {
    try {
      final uri = _uri(path);
      final bodyJson = json.encode(body);
      if (kDebugMode) {
        debugPrint('ApiService PUT -> $uri');
        debugPrint('Headers: $_sanitizedHeaders');
        debugPrint('Request body: ${_sanitizeBody(body)}');
      }
      final response = await _client.put(uri, headers: _headers, body: bodyJson).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService PUT <- ${response.statusCode} $uri');
      }
      return _handleResponse(response);
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('ApiService PUT $path error: $e');
        debugPrint('$st');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final uri = _uri(path);
      if (kDebugMode) {
        debugPrint('ApiService DELETE -> $uri');
        debugPrint('Headers: $_sanitizedHeaders');
      }
      final response = await _client.delete(uri, headers: _headers).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService DELETE <- ${response.statusCode} $uri');
      }
      return _handleResponse(response);
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('ApiService DELETE $path error: $e');
        debugPrint('$st');
      }
      rethrow;
    }
  }

  Future<http.Response> getRaw(String path) async {
    try {
      final uri = _uri(path);
      if (kDebugMode) {
        debugPrint('ApiService GET_RAW -> $uri');
        debugPrint('Headers: $_sanitizedHeaders');
      }
      final response = await _client.get(uri, headers: _headers).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService GET_RAW <- ${response.statusCode} $uri');
      }
      return response;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('ApiService GET_RAW $path error: $e');
        debugPrint('$st');
      }
      rethrow;
    }
  }

  Future<Uint8List> getBytes(String path) async {
    final response = await getRaw(path);
    if (response.statusCode >= 400) {
      throw ApiException(
        'Error al obtener archivo (${response.statusCode})',
        statusCode: response.statusCode,
      );
    }
    return response.bodyBytes;
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required List<int> fileBytes,
    required String filename,
    required String fileField,
    Map<String, String>? fields,
  }) async {
    try {
      final token = await loadToken();
      final uri = _uri(path);
      final request = http.MultipartRequest('POST', uri);
      request.headers['Accept'] = 'application/json';
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      if (fields != null) {
        request.fields.addAll(fields);
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          fileBytes,
          filename: filename,
        ),
      );

      final streamed = await _client.send(request).timeout(ApiConfig.timeout);
      final response = await http.Response.fromStream(streamed);
      return _handleResponse(response);
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('ApiService POST_MULTIPART $path error: $e');
        debugPrint('$st');
      }
      rethrow;
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode == 401) {
      _token = null;
      SharedPreferences.getInstance().then((prefs) {
        prefs.remove('auth_token');
        prefs.remove('auth_user');
      });
      _unauthorizedController.add(null);
      throw ApiException('Sesión expirada', statusCode: 401);
    }

    if (response.statusCode == 204 || response.body.trim().isEmpty) {
      return {};
    }

    final body = json.decode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 400) {
      final errors = body['errors'] is Map<String, dynamic>
          ? body['errors'] as Map<String, dynamic>
          : null;
      throw ApiException(
        body['message'] ?? 'Error desconocido',
        statusCode: response.statusCode,
        errors: errors,
      );
    }

    return body;
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiException(this.message, {this.statusCode, this.errors});

  bool get isValidationError =>
      statusCode == 422 ||
      message.toLowerCase().contains('validation_failed') ||
      message.toLowerCase().contains('validation failed') ||
      (errors != null && errors!.isNotEmpty);

  Map<String, List<String>> get fieldErrors {
    final result = <String, List<String>>{};
    if (errors == null) return result;

    for (final entry in errors!.entries) {
      final key = entry.key;
      final val = entry.value;
      if (val is List) {
        result[key] = val.map((e) => e.toString()).toList();
      } else if (val != null) {
        result[key] = [val.toString()];
      }
    }
    return result;
  }

  static String formatFieldName(String field) {
    const dict = <String, String>{
      'email': 'Correo electrónico',
      'password': 'Contraseña',
      'password_confirmation': 'Confirmación de contraseña',
      'first_name': 'Nombre',
      'last_name': 'Apellido',
      'identification': 'Cédula / Identificación',
      'phone': 'Teléfono',
      'gender': 'Género',
      'birth_date': 'Fecha de nacimiento',
      'address': 'Dirección',
      'name': 'Nombre',
      'description': 'Descripción',
      'diagnostic': 'Diagnóstico',
      'diet': 'Dieta',
      'comments': 'Comentarios / Indicaciones',
      'allergy': 'Alergias',
      'room_id': 'Consultorio',
      'patient_id': 'Paciente',
      'specialty_id': 'Especialidad',
      'temp': 'Temperatura',
      'weight': 'Peso',
      'height': 'Altura',
      'pressure': 'Presión arterial',
      'saturation': 'Saturación de oxígeno',
      'ppm': 'PPM',
      'signature': 'Firma médica',
      'save_signature': 'Guardar firma',
      'saved_signature': 'Firma guardada',
      'medicaments': 'Medicamentos',
      'active_ingredient': 'Principio activo',
      'dosage': 'Dosis',
      'frequency': 'Frecuencia',
      'duration': 'Duración',
      'medicament_quantity': 'Cantidad de medicamento',
      'medicament_quantity_letters': 'Cantidad en letras',
      'recommended_brand': 'Marca comercial sugerida',
      'examined_at': 'Fecha de examen',
      'laboratory_name': 'Laboratorio / Centro',
      'findings': 'Hallazgos',
      'scheduled_at': 'Fecha y hora programada',
      'starts_at': 'Hora de inicio',
      'ends_at': 'Hora de fin',
      'reason': 'Motivo',
      'status': 'Estado',
      'type': 'Tipo',
      'file': 'Archivo',
      'notes': 'Notas',
    };

    final lower = field.toLowerCase();
    if (dict.containsKey(lower)) {
      return '${dict[lower]} ($field)';
    }

    if (field.contains('.')) {
      final parts = field.split('.');
      final lastPart = parts.last;
      final humanLast = dict[lastPart.toLowerCase()] ?? lastPart;
      return '$humanLast ($field)';
    }

    final pretty = field.replaceAll('_', ' ');
    if (pretty.isNotEmpty) {
      return '${pretty[0].toUpperCase()}${pretty.substring(1)} ($field)';
    }
    return field;
  }

  @override
  String toString() {
    if (isValidationError && errors != null && errors!.isNotEmpty) {
      final buffer = StringBuffer();
      final header = (message.isNotEmpty && message.toLowerCase() != 'validation_failed')
          ? 'Error de validación (validation_failed) - $message'
          : 'Error de validación (validation_failed)';
      buffer.writeln(header);
      buffer.writeln('Campos incorrectos:');

      for (final entry in fieldErrors.entries) {
        final fieldLabel = formatFieldName(entry.key);
        for (final msg in entry.value) {
          buffer.writeln('• $fieldLabel: $msg');
        }
      }
      return buffer.toString().trim();
    }

    if (message.toLowerCase() == 'validation_failed') {
      return 'Error de validación (validation_failed): Por favor verifica los campos del formulario.';
    }

    return message;
  }
}

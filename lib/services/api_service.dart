import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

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
        debugPrint('Headers: $_headers');
      }
      final response = await http.get(uri, headers: _headers).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService GET <- ${response.statusCode} ${uri}');
        debugPrint('Response body: ${response.body}');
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
        debugPrint('Headers: $_headers');
        debugPrint('Request body: $bodyJson');
      }
      final response = await http.post(uri, headers: _headers, body: bodyJson).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService POST <- ${response.statusCode} ${uri}');
        debugPrint('Response body: ${response.body}');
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
        debugPrint('Headers: $_headers');
        debugPrint('Request body: $bodyJson');
      }
      final response = await http.put(uri, headers: _headers, body: bodyJson).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService PUT <- ${response.statusCode} ${uri}');
        debugPrint('Response body: ${response.body}');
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
        debugPrint('Headers: $_headers');
      }
      final response = await http.delete(uri, headers: _headers).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService DELETE <- ${response.statusCode} ${uri}');
        debugPrint('Response body: ${response.body}');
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
        debugPrint('Headers: $_headers');
      }
      final response = await http.get(uri, headers: _headers).timeout(ApiConfig.timeout);
      if (kDebugMode) {
        debugPrint('ApiService GET_RAW <- ${response.statusCode} ${uri}');
        debugPrint('Response body: ${response.body}');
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

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode == 401) {
      _token = null;
      SharedPreferences.getInstance().then((prefs) {
        prefs.remove('auth_token');
        prefs.remove('auth_user');
      });
      throw ApiException('Sesión expirada', statusCode: 401);
    }

    final body = json.decode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 400) {
      throw ApiException(
        body['message'] ?? 'Error desconocido',
        statusCode: response.statusCode,
      );
    }

    return body;
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

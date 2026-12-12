import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// Contrato segregado para operaciones JSON autenticadas.
abstract class IJsonApiClient {
  Future<void> setToken(String? token);
  Future<String?> loadToken();

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  });

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  });

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  });

  Future<Map<String, dynamic>> delete(String path);
}

/// Contrato segregado para descargas binarias o respuestas crudas.
abstract class IBinaryDownloader {
  Future<http.Response> getRaw(String path);
  Future<Uint8List> getBytes(String path);
}

/// Contrato segregado para subida multipart (con soporte de streaming por ruta o bytes en Web).
abstract class IMultipartApiClient {
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    List<int>? fileBytes,
    String? filePath,
    required String filename,
    required String fileField,
    Map<String, String>? fields,
  });
}

/// Contrato unificado para el cliente de comunicación con la API.
abstract class IApiClient implements IJsonApiClient, IBinaryDownloader, IMultipartApiClient {}

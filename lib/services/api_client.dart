import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// Contrato abstracto para el cliente de comunicación con la API (DIP e ISP de SOLID).
abstract class IApiClient {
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

  Future<http.Response> getRaw(String path);

  Future<Uint8List> getBytes(String path);

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required List<int> fileBytes,
    required String filename,
    required String fileField,
    Map<String, String>? fields,
  });
}

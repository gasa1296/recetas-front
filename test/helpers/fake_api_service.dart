import 'dart:typed_data';
import 'package:front/services/api_service.dart';
import 'package:front/services/auth_storage.dart';
import 'package:http/http.dart' as http;

/// FakeApiService para pruebas de widgets completamente herméticas y sin sockets reales.
class FakeApiService extends ApiService {
  FakeApiService() : super.withDeps(storage: InMemoryAuthStorage());

  final Map<String, dynamic> responses = {
    '/rooms': {'data': []},
    '/genders': {
      'data': {'male': 'Masculino', 'female': 'Femenino', 'other': 'Otro'}
    },
    '/prescription-status': {'data': {}},
    '/specialty': {'data': {'id': 1, 'name': 'Medicina General'}},
  };

  @override
  Future<Map<String, dynamic>> get(String path, {Map<String, String>? queryParams}) async {
    if (responses.containsKey(path)) {
      return responses[path] as Map<String, dynamic>;
    }
    return {'data': [], 'meta': {'current_page': 1, 'last_page': 1, 'total': 0}};
  }

  @override
  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body}) async {
    return {'data': body ?? {}, 'message': 'Success'};
  }

  @override
  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) async {
    return {'data': body ?? {}, 'message': 'Success'};
  }

  @override
  Future<Map<String, dynamic>> delete(String path) async {
    return {'message': 'Deleted'};
  }

  @override
  Future<http.Response> getRaw(String path) async {
    return http.Response('%PDF-1.4 mock content', 200);
  }

  @override
  Future<Uint8List> getBytes(String path) async {
    return Uint8List.fromList([0x25, 0x50, 0x44, 0x46]);
  }

  @override
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    List<int>? fileBytes,
    String? filePath,
    required String filename,
    required String fileField,
    Map<String, String>? fields,
  }) async {
    return {'data': fields ?? {}, 'message': 'Uploaded'};
  }
}

import 'dart:typed_data';
import 'api_service.dart';
import '../models/pagination.dart';
import '../models/prescription.dart';

class PrescriptionService {
  final ApiService _api = ApiService();

  Future<Paged<Prescription>> list({Map<String, String>? queryParams}) async {
    final response = await _api.get('/prescriptions', queryParams: queryParams);
    final items = (response['data'] as List)
        .map((j) => Prescription.fromJson(j))
        .toList();
    final meta = PaginationMeta.fromJson(response['meta'] as Map<String, dynamic>?);
    return Paged(items: items, meta: meta);
  }

  Future<Prescription> get(dynamic id) async {
    final response = await _api.get('/prescriptions/$id');
    return Prescription.fromJson(response['data']);
  }

  Future<Prescription> create(Prescription prescription) async {
    final response = await _api.post('/prescriptions', body: prescription.toJson());
    return Prescription.fromJson(response['data']);
  }

  Future<Prescription> update(dynamic id, Prescription prescription) async {
    final response = await _api.put('/prescriptions/$id', body: prescription.toJson());
    return Prescription.fromJson(response['data']);
  }

  Future<void> delete(dynamic id) async {
    await _api.delete('/prescriptions/$id');
  }

  Future<Prescription> finish(dynamic id, {String? signature}) async {
    final response = await _api.post('/prescriptions/$id/finish', body: {
      'signature': ?signature,
    });
    return Prescription.fromJson(response['data']);
  }

  Future<Uint8List> getFile(dynamic id) async {
    final response = await _api.getRaw('/prescriptions/$id/file');
    return response.bodyBytes;
  }
}

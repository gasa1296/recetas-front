import 'dart:typed_data';
import 'api_client.dart';
import 'api_service.dart';
import '../models/clinical_record.dart';
import '../models/pagination.dart';
import '../models/prescription.dart';

class PrescriptionService {
  final IApiClient _api;

  PrescriptionService({IApiClient? api}) : _api = api ?? ApiService();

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

  Future<Prescription> finish(dynamic id, {String? signature, bool? saveSignature}) async {
    final response = await _api.post('/prescriptions/$id/finish', body: {
      'signature': ?signature,
      'save_signature': ?saveSignature,
    });
    return Prescription.fromJson(response['data']);
  }

  Future<Prescription> nullPrescription(dynamic id) async {
    final response = await _api.post('/prescriptions/$id/null');
    return Prescription.fromJson(response['data']);
  }

  Future<Uint8List> getFile(dynamic id) async {
    final response = await _api.getRaw('/prescriptions/$id/file');
    if (response.statusCode >= 400) {
      throw Exception('Error del servidor (${response.statusCode}): ${response.body}');
    }
    final bytes = response.bodyBytes;
    if (bytes.length < 4 || bytes[0] != 0x25 || bytes[1] != 0x50 || bytes[2] != 0x44 || bytes[3] != 0x46) {
      throw Exception('El documento recibido no es un PDF válido.');
    }
    return bytes;
  }

  Future<void> resend(dynamic id) async {
    await _api.post('/prescriptions/$id/resend');
  }

  Future<Prescription> clonePrescription(dynamic id) async {
    final response = await _api.post('/prescriptions/$id/clone');
    return Prescription.fromJson(response['data']);
  }

  Future<ClinicalCheckResult> clinicalCheck({
    int? patientId,
    String? allergy,
    required List<int> medicamentIds,
  }) async {
    final response = await _api.post('/prescriptions/clinical-check', body: {
      'patient_id': ?patientId,
      if (allergy != null && allergy.trim().isNotEmpty) 'allergy': allergy.trim(),
      'medicament_ids': medicamentIds,
    });
    return ClinicalCheckResult.fromJson(
      (response['data'] as Map<String, dynamic>?) ?? <String, dynamic>{},
    );
  }
}

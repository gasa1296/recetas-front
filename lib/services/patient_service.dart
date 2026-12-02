import 'api_client.dart';
import 'api_service.dart';
import '../models/clinical_record.dart';
import '../models/pagination.dart';
import '../models/patient.dart';

class PatientService {
  final IApiClient _api;

  PatientService({IApiClient? api}) : _api = api ?? ApiService();

  Future<Paged<Patient>> list({Map<String, String>? queryParams}) async {
    final response = await _api.get('/patients', queryParams: queryParams);
    final items = (response['data'] as List)
        .map((j) => Patient.fromJson(j))
        .toList();
    final meta = PaginationMeta.fromJson(response['meta'] as Map<String, dynamic>?);
    return Paged(items: items, meta: meta);
  }

  Future<Patient> get(dynamic id) async {
    final response = await _api.get('/patients/$id');
    return Patient.fromJson(response['data']);
  }

  Future<Patient> create(Patient patient) async {
    final response = await _api.post('/patients', body: patient.toJson());
    return Patient.fromJson(response['data']);
  }

  Future<Patient> update(dynamic id, Patient patient) async {
    final response = await _api.put('/patients/$id', body: patient.toJson());
    return Patient.fromJson(response['data']);
  }

  Future<void> delete(dynamic id) async {
    await _api.delete('/patients/$id');
  }

  Future<PatientClinicalRecord> getClinicalRecord(dynamic patientId) async {
    final response = await _api.get('/patients/$patientId/clinical-record');
    return PatientClinicalRecord.fromJson(
      (response['data'] as Map<String, dynamic>?) ?? <String, dynamic>{},
    );
  }
}

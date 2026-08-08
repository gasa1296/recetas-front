import 'api_service.dart';
import '../models/patient.dart';

class PatientService {
  final ApiService _api = ApiService();

  Future<List<Patient>> list({Map<String, String>? queryParams}) async {
    final response = await _api.get('/patients', queryParams: queryParams);
    final data = response['data'];
    return (data as List).map((j) => Patient.fromJson(j)).toList();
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
}

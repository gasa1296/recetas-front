import 'api_client.dart';
import 'api_service.dart';
import '../models/prescription_template.dart';

class PrescriptionTemplateService {
  final IApiClient _api;

  PrescriptionTemplateService({IApiClient? api}) : _api = api ?? ApiService();

  Future<List<PrescriptionTemplate>> list({Map<String, String>? queryParams}) async {
    final response = await _api.get('/prescription-templates', queryParams: queryParams);
    final data = response['data'];
    return (data as List).map((j) => PrescriptionTemplate.fromJson(j)).toList();
  }

  Future<PrescriptionTemplate> get(dynamic id) async {
    final response = await _api.get('/prescription-templates/$id');
    return PrescriptionTemplate.fromJson(response['data']);
  }

  Future<PrescriptionTemplate> create(PrescriptionTemplate template) async {
    final response = await _api.post('/prescription-templates', body: template.toJson());
    return PrescriptionTemplate.fromJson(response['data']);
  }

  Future<PrescriptionTemplate> update(dynamic id, PrescriptionTemplate template) async {
    final response = await _api.put('/prescription-templates/$id', body: template.toJson());
    return PrescriptionTemplate.fromJson(response['data']);
  }

  Future<void> delete(dynamic id) async {
    await _api.delete('/prescription-templates/$id');
  }
}

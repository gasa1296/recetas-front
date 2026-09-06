import 'api_client.dart';
import 'api_service.dart';
import '../models/specialty.dart';

class SpecialtyService {
  final IApiClient _api;

  SpecialtyService({IApiClient? api}) : _api = api ?? ApiService();

  Future<Specialty> get({Map<String, String>? queryParams}) async {
    final response = await _api.get('/specialty', queryParams: queryParams);
    return Specialty.fromJson(response['data']);
  }

  Future<Specialty> create(Specialty specialty) async {
    final response = await _api.post('/specialty', body: specialty.toJson());
    return Specialty.fromJson(response['data']);
  }

  Future<Specialty> update(Specialty specialty) async {
    final response = await _api.put('/specialty', body: specialty.toJson());
    return Specialty.fromJson(response['data']);
  }
}

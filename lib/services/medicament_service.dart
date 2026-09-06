import 'api_client.dart';
import 'api_service.dart';
import '../models/medicament.dart';

class MedicamentService {
  final IApiClient _api;

  MedicamentService({IApiClient? api}) : _api = api ?? ApiService();

  Future<List<Medicament>> list({Map<String, String>? queryParams}) async {
    final response = await _api.get('/medicaments', queryParams: queryParams);
    final data = response['data'];
    return (data as List).map((j) => Medicament.fromJson(j)).toList();
  }

  Future<Medicament> get(dynamic id) async {
    final response = await _api.get('/medicaments/$id');
    return Medicament.fromJson(response['data']);
  }
}

import 'api_service.dart';

class GeneralService {
  final ApiService _api = ApiService();

  Future<Map<String, String>> listGenders() async {
    final response = await _api.get('/genders');
    final data = response['data'];
    return (data as Map<String, dynamic>).map((k, v) => MapEntry(k, v.toString()));
  }

  Future<Map<String, String>> listPrescriptionStatuses() async {
    final response = await _api.get('/prescription-statuses');
    final data = response['data'];
    return (data as Map<String, dynamic>).map((k, v) => MapEntry(k, v.toString()));
  }
}

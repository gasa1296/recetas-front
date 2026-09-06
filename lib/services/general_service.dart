import 'api_client.dart';
import 'api_service.dart';

class GeneralService {
  final IApiClient _api;
  static Map<String, String>? _cachedGenders;
  static Map<String, String>? _cachedStatuses;

  GeneralService({IApiClient? api}) : _api = api ?? ApiService();

  static void clearCache() {
    _cachedGenders = null;
    _cachedStatuses = null;
  }

  Future<Map<String, String>> listGenders({bool refresh = false}) async {
    if (!refresh && _cachedGenders != null && _cachedGenders!.isNotEmpty) {
      return _cachedGenders!;
    }
    final response = await _api.get('/genders');
    final data = response['data'];
    _cachedGenders = (data as Map<String, dynamic>).map((k, v) => MapEntry(k, v.toString()));
    return _cachedGenders!;
  }

  Future<Map<String, String>> listPrescriptionStatuses({bool refresh = false}) async {
    if (!refresh && _cachedStatuses != null && _cachedStatuses!.isNotEmpty) {
      return _cachedStatuses!;
    }
    final response = await _api.get('/prescription-status');
    final data = response['data'];
    _cachedStatuses = (data as Map<String, dynamic>).map((k, v) => MapEntry(k, v.toString()));
    return _cachedStatuses!;
  }
}

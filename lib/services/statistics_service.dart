import '../models/laboratory.dart';
import '../models/prescription_statistics.dart';
import 'api_client.dart';
import 'api_service.dart';

class StatisticsService {
  final IApiClient _api;

  StatisticsService({IApiClient? api}) : _api = api ?? ApiService();

  Future<StatisticsOverview> getOverview({
    String? from,
    String? to,
    int? roomId,
  }) async {
    final queryParams = <String, String>{};
    if (from != null) queryParams['from'] = from;
    if (to != null) queryParams['to'] = to;
    if (roomId != null) queryParams['room_id'] = roomId.toString();

    final uri = Uri(path: '/statistics/overview', queryParameters: queryParams.isNotEmpty ? queryParams : null);
    final response = await _api.get(uri.toString());

    if (response['success'] == true && response['data'] != null) {
      return StatisticsOverview.fromJson(response['data'] as Map<String, dynamic>);
    }
    return StatisticsOverview.empty;
  }

  Future<List<MedicamentStat>> getByMedicament({
    int limit = 10,
    String? from,
    String? to,
  }) async {
    final queryParams = <String, String>{'limit': limit.toString()};
    if (from != null) queryParams['from'] = from;
    if (to != null) queryParams['to'] = to;

    final uri = Uri(path: '/statistics/by-medicament', queryParameters: queryParams);
    final response = await _api.get(uri.toString());

    if (response['data'] is List) {
      return (response['data'] as List)
          .map((item) => MedicamentStat.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<BrandStat>> getByBrand({
    int limit = 10,
    String? from,
    String? to,
  }) async {
    final queryParams = <String, String>{'limit': limit.toString()};
    if (from != null) queryParams['from'] = from;
    if (to != null) queryParams['to'] = to;

    final uri = Uri(path: '/statistics/by-brand', queryParameters: queryParams);
    final response = await _api.get(uri.toString());

    if (response['data'] is List) {
      return (response['data'] as List)
          .map((item) => BrandStat.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<LaboratoryStat>> getByLaboratory({
    int limit = 10,
    String? from,
    String? to,
  }) async {
    final queryParams = <String, String>{'limit': limit.toString()};
    if (from != null) queryParams['from'] = from;
    if (to != null) queryParams['to'] = to;

    final uri = Uri(path: '/statistics/by-laboratory', queryParameters: queryParams);
    final response = await _api.get(uri.toString());

    if (response['data'] is List) {
      return (response['data'] as List)
          .map((item) => LaboratoryStat.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<PatientStat>> getByPatient({
    int limit = 10,
    String? from,
    String? to,
  }) async {
    final queryParams = <String, String>{'limit': limit.toString()};
    if (from != null) queryParams['from'] = from;
    if (to != null) queryParams['to'] = to;

    final uri = Uri(path: '/statistics/by-patient', queryParameters: queryParams);
    final response = await _api.get(uri.toString());

    if (response['data'] is List) {
      return (response['data'] as List)
          .map((item) => PatientStat.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<TimelineStat>> getTimeline({
    String? from,
    String? to,
  }) async {
    final queryParams = <String, String>{};
    if (from != null) queryParams['from'] = from;
    if (to != null) queryParams['to'] = to;

    final uri = Uri(path: '/statistics/timeline', queryParameters: queryParams.isNotEmpty ? queryParams : null);
    final response = await _api.get(uri.toString());

    if (response['data'] is List) {
      return (response['data'] as List)
          .map((item) => TimelineStat.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<Laboratory>> getLaboratories() async {
    final response = await _api.get('/laboratories');
    if (response['data'] is List) {
      return (response['data'] as List)
          .map((item) => Laboratory.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}

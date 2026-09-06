import 'api_client.dart';
import 'api_service.dart';
import '../models/appointment.dart';
import '../models/pagination.dart';

class AppointmentService {
  final IApiClient _api;

  AppointmentService({IApiClient? api}) : _api = api ?? ApiService();

  Future<Paged<Appointment>> list({Map<String, String>? queryParams}) async {
    final response = await _api.get('/appointments', queryParams: queryParams);
    final items = (response['data'] as List)
        .map((j) => Appointment.fromJson(j))
        .toList();
    final meta = PaginationMeta.fromJson(response['meta'] as Map<String, dynamic>?);
    return Paged(items: items, meta: meta);
  }

  Future<Appointment> get(dynamic id) async {
    final response = await _api.get('/appointments/$id');
    return Appointment.fromJson(response['data']);
  }

  Future<Appointment> create(Appointment appointment) async {
    final response = await _api.post('/appointments', body: appointment.toJson());
    return Appointment.fromJson(response['data']);
  }

  Future<Appointment> update(dynamic id, Appointment appointment) async {
    final response = await _api.put('/appointments/$id', body: appointment.toJson());
    return Appointment.fromJson(response['data']);
  }

  Future<void> delete(dynamic id) async {
    await _api.delete('/appointments/$id');
  }

  Future<Appointment> updateStatus(dynamic id, String status) async {
    final response = await _api.post('/appointments/$id/status', body: {
      'status': status,
    });
    return Appointment.fromJson(response['data']);
  }
}

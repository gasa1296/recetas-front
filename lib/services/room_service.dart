import 'api_client.dart';
import 'api_service.dart';
import '../models/room.dart';

class RoomService {
  final IApiClient _api;

  RoomService({IApiClient? api}) : _api = api ?? ApiService();

  Future<List<Room>> list({Map<String, String>? queryParams}) async {
    final response = await _api.get('/rooms', queryParams: queryParams);
    final data = response['data'];
    return (data as List).map((j) => Room.fromJson(j)).toList();
  }

  Future<Room> get(dynamic id) async {
    final response = await _api.get('/rooms/$id');
    return Room.fromJson(response['data']);
  }

  Future<Room> create(Room room) async {
    final response = await _api.post('/rooms', body: room.toJson());
    return Room.fromJson(response['data']);
  }

  Future<Room> update(dynamic id, Room room) async {
    final response = await _api.put('/rooms/$id', body: room.toJson());
    return Room.fromJson(response['data']);
  }

  Future<void> delete(dynamic id) async {
    await _api.delete('/rooms/$id');
  }
}

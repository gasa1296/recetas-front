import 'package:flutter/foundation.dart';
import '../models/room.dart';
import '../services/room_service.dart';

class RoomsProvider extends ChangeNotifier {
  final RoomService _roomService;

  RoomsProvider({RoomService? roomService})
      : _roomService = roomService ?? RoomService();

  List<Room> _items = [];
  bool _loading = false;

  List<Room> get items => _items;
  bool get loading => _loading;

  Future<void> fetchRooms() async {
    _loading = true;
    notifyListeners();

    try {
      _items = await _roomService.list();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Room> loadRoom(int id) async {
    final existing = _items.where((r) => r.id == id).toList();
    if (existing.isNotEmpty) return existing.first;

    _loading = true;
    notifyListeners();

    try {
      return await _roomService.get(id);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> saveRoom(int? id, Room room) async {
    _loading = true;
    notifyListeners();

    try {
      if (id != null) {
        await _roomService.update(id, room);
      } else {
        await _roomService.create(room);
      }
      await fetchRooms();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> removeRoom(int id) async {
    _loading = true;
    notifyListeners();

    try {
      await _roomService.delete(id);
      _items = _items.where((r) => r.id != id).toList();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}

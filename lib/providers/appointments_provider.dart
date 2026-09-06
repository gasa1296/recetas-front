import 'package:flutter/foundation.dart';
import '../models/appointment.dart';
import '../services/appointment_service.dart';

class AppointmentsProvider extends ChangeNotifier {
  final AppointmentService _service;

  AppointmentsProvider({AppointmentService? appointmentService})
      : _service = appointmentService ?? AppointmentService();

  List<Appointment> _items = [];
  bool _loading = false;
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  DateTime _selectedDate = DateTime.now();
  String? _statusFilter;

  List<Appointment> get items => _items;
  bool get loading => _loading;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  DateTime get selectedDate => _selectedDate;
  String? get statusFilter => _statusFilter;

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    fetchAppointmentsForSelectedDate();
  }

  void setStatusFilter(String? status) {
    _statusFilter = status;
    fetchAppointmentsForSelectedDate();
  }

  Future<void> fetchAppointments({
    DateTime? from,
    DateTime? to,
    String? status,
    int page = 1,
  }) async {
    _loading = true;
    notifyListeners();

    try {
      final queryParams = <String, String>{
        'page': '$page',
      };
      if (from != null) {
        queryParams['from'] = from.toIso8601String();
      }
      if (to != null) {
        queryParams['to'] = to.toIso8601String();
      }
      final effectiveStatus = status ?? _statusFilter;
      if (effectiveStatus != null && effectiveStatus.isNotEmpty) {
        queryParams['status'] = effectiveStatus;
      }

      final result = await _service.list(queryParams: queryParams);
      _items = result.items;
      _currentPage = result.meta.currentPage;
      _lastPage = result.meta.lastPage;
      _total = result.meta.total;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAppointmentsForSelectedDate() async {
    final startOfDay = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 0, 0, 0);
    final endOfDay = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 23, 59, 59);

    await fetchAppointments(from: startOfDay, to: endOfDay);
  }

  Future<Appointment> saveAppointment(int? id, Appointment appointment) async {
    _loading = true;
    notifyListeners();

    try {
      Appointment result;
      if (id != null) {
        result = await _service.update(id, appointment);
      } else {
        result = await _service.create(appointment);
      }
      await fetchAppointmentsForSelectedDate();
      return result;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Appointment> updateStatus(int id, String newStatus) async {
    _loading = true;
    notifyListeners();

    try {
      final updated = await _service.updateStatus(id, newStatus);
      final index = _items.indexWhere((a) => a.id == id);
      if (index != -1) {
        _items[index] = updated;
      }
      return updated;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> removeAppointment(int id) async {
    _loading = true;
    notifyListeners();

    try {
      await _service.delete(id);
      _items.removeWhere((a) => a.id == id);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}

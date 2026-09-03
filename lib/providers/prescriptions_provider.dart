import 'package:flutter/foundation.dart';
import '../models/prescription.dart';
import '../services/prescription_service.dart';

class PrescriptionsProvider extends ChangeNotifier {
  final PrescriptionService _prescriptionService = PrescriptionService();

  List<Prescription> _items = [];
  bool _loading = false;
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;

  List<Prescription> get items => _items;
  bool get loading => _loading;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  bool get hasNextPage => _currentPage < _lastPage;
  bool get hasPreviousPage => _currentPage > 1;

  Future<void> fetchPrescriptions({int page = 1}) async {
    _loading = true;
    notifyListeners();

    try {
      final result = await _prescriptionService.list(queryParams: {'page': '$page'});
      _items = result.items;
      _currentPage = result.meta.currentPage;
      _lastPage = result.meta.lastPage;
      _total = result.meta.total;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> nextPage() async {
    if (!hasNextPage) return;
    await fetchPrescriptions(page: _currentPage + 1);
  }

  Future<void> previousPage() async {
    if (!hasPreviousPage) return;
    await fetchPrescriptions(page: _currentPage - 1);
  }

  Future<Prescription> loadPrescription(int id) async {
    final existing = _items.where((p) => p.id == id).toList();
    if (existing.isNotEmpty) return existing.first;

    _loading = true;
    notifyListeners();

    try {
      return await _prescriptionService.get(id);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Prescription> savePrescription(int? id, Prescription prescription) async {
    _loading = true;
    notifyListeners();

    try {
      Prescription result;
      if (id != null) {
        result = await _prescriptionService.update(id, prescription);
      } else {
        result = await _prescriptionService.create(prescription);
      }
      await fetchPrescriptions();
      return result;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> removePrescription(int id) async {
    _loading = true;
    notifyListeners();

    try {
      await _prescriptionService.delete(id);
      _items = _items.where((p) => p.id != id).toList();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Prescription> finishPrescription(int id, {String? signature}) async {
    _loading = true;
    notifyListeners();

    try {
      final result = await _prescriptionService.finish(id, signature: signature);
      await fetchPrescriptions();
      return result;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Prescription> nullPrescription(int id) async {
    _loading = true;
    notifyListeners();

    try {
      final result = await _prescriptionService.nullPrescription(id);
      await fetchPrescriptions();
      return result;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}

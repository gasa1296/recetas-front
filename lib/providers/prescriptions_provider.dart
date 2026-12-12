import 'package:flutter/foundation.dart';
import '../models/prescription.dart';
import '../services/prescription_service.dart';

class PrescriptionsProvider extends ChangeNotifier {
  final PrescriptionService _prescriptionService;

  PrescriptionsProvider({PrescriptionService? prescriptionService})
      : _prescriptionService = prescriptionService ?? PrescriptionService();

  List<Prescription> _items = [];
  bool _loading = false;
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;

  int? _activeStatus;
  String? _activeSearch;

  List<Prescription> get items => _items;
  bool get loading => _loading;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  int? get activeStatus => _activeStatus;
  String? get activeSearch => _activeSearch;
  bool get hasNextPage => _currentPage < _lastPage;
  bool get hasPreviousPage => _currentPage > 1;

  Future<void> fetchPrescriptions({
    int page = 1,
    int? status,
    bool clearStatus = false,
    String? search,
    bool clearSearch = false,
  }) async {
    _loading = true;
    notifyListeners();

    if (clearStatus) {
      _activeStatus = null;
    } else if (status != null) {
      _activeStatus = status;
    }

    if (clearSearch) {
      _activeSearch = null;
    } else if (search != null) {
      _activeSearch = search;
    }

    try {
      final queryParams = <String, String>{'page': '$page'};
      if (_activeStatus != null) {
        queryParams['status'] = '$_activeStatus';
      }
      if (_activeSearch != null && _activeSearch!.isNotEmpty) {
        queryParams['search'] = _activeSearch!;
      }

      final result = await _prescriptionService.list(queryParams: queryParams);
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

  Future<Prescription> loadPrescription(int id, {bool forceRefresh = true}) async {
    if (!forceRefresh) {
      final existing = _items.where((p) => p.id == id).toList();
      if (existing.isNotEmpty) return existing.first;
    }

    _loading = true;
    notifyListeners();

    try {
      final detailed = await _prescriptionService.get(id);
      final idx = _items.indexWhere((p) => p.id == id);
      if (idx != -1) {
        _items[idx] = detailed;
      }
      return detailed;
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

  Future<Prescription> finishPrescription(int id, {String? signature, bool? saveSignature}) async {
    _loading = true;
    notifyListeners();

    try {
      final result = await _prescriptionService.finish(id, signature: signature, saveSignature: saveSignature);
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

  Future<void> resendPrescription(int id) async {
    _loading = true;
    notifyListeners();

    try {
      await _prescriptionService.resend(id);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Uint8List> getPrescriptionFile(int id) {
    return _prescriptionService.getFile(id);
  }

  Future<Prescription> clonePrescription(int id) async {
    _loading = true;
    notifyListeners();

    try {
      final result = await _prescriptionService.clonePrescription(id);
      await fetchPrescriptions();
      return result;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}

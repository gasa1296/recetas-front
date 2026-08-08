import 'package:flutter/foundation.dart';
import '../models/prescription.dart';
import '../services/prescription_service.dart';

class PrescriptionsProvider extends ChangeNotifier {
  final PrescriptionService _prescriptionService = PrescriptionService();

  List<Prescription> _items = [];
  bool _loading = false;

  List<Prescription> get items => _items;
  bool get loading => _loading;

  Future<void> fetchPrescriptions() async {
    _loading = true;
    notifyListeners();

    try {
      _items = await _prescriptionService.list();
    } finally {
      _loading = false;
      notifyListeners();
    }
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
}

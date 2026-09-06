import 'package:flutter/foundation.dart';
import '../models/examination.dart';
import '../models/patient_media.dart';
import '../services/examination_service.dart';

class ExaminationsProvider extends ChangeNotifier {
  final ExaminationService _service;

  ExaminationsProvider({ExaminationService? examinationService})
      : _service = examinationService ?? ExaminationService();

  int? _selectedPatientId;
  List<Examination> _items = [];
  bool _loading = false;
  String? _typeFilter;
  String? _statusFilter;
  String _search = '';
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;

  int? get selectedPatientId => _selectedPatientId;
  List<Examination> get items => _items;
  bool get loading => _loading;
  String? get typeFilter => _typeFilter;
  String? get statusFilter => _statusFilter;
  String get search => _search;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;

  int get totalLaboratory => _items.where((e) => e.isLaboratory).length;
  int get totalImaging => _items.where((e) => e.isImaging).length;
  int get totalPathology => _items.where((e) => e.isPathology).length;
  int get totalCardiology => _items.where((e) => e.isCardiology).length;

  void setPatient(int patientId) {
    if (_selectedPatientId != patientId) {
      _selectedPatientId = patientId;
      _items = [];
      fetchExaminations();
    }
  }

  void setTypeFilter(String? type) {
    _typeFilter = type;
    fetchExaminations();
  }

  void setStatusFilter(String? status) {
    _statusFilter = status;
    fetchExaminations();
  }

  void setSearch(String query) {
    _search = query;
    fetchExaminations();
  }

  Future<void> fetchExaminations({int page = 1}) async {
    if (_selectedPatientId == null) return;

    _loading = true;
    notifyListeners();

    try {
      final paged = await _service.list(
        _selectedPatientId!,
        type: _typeFilter,
        status: _statusFilter,
        search: _search.isNotEmpty ? _search : null,
        page: page,
      );
      _items = paged.items;
      _currentPage = paged.meta.currentPage;
      _lastPage = paged.meta.lastPage;
      _total = paged.meta.total;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Examination> createExamination({
    required String name,
    required String type,
    DateTime? examinedAt,
    String? laboratoryName,
    String? findings,
    String status = 'completed',
    List<int>? fileBytes,
    String? filename,
  }) async {
    if (_selectedPatientId == null) {
      throw Exception('No hay un paciente seleccionado.');
    }

    _loading = true;
    notifyListeners();

    try {
      final created = await _service.create(
        _selectedPatientId!,
        name: name,
        type: type,
        examinedAt: examinedAt,
        laboratoryName: laboratoryName,
        findings: findings,
        status: status,
        fileBytes: fileBytes,
        filename: filename,
      );
      _items.insert(0, created);
      _total++;
      return created;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Examination> updateExamination(
    int examinationId, {
    String? name,
    String? type,
    DateTime? examinedAt,
    String? laboratoryName,
    String? findings,
    String? status,
  }) async {
    if (_selectedPatientId == null) {
      throw Exception('No hay un paciente seleccionado.');
    }

    _loading = true;
    notifyListeners();

    try {
      final updated = await _service.update(
        _selectedPatientId!,
        examinationId,
        name: name,
        type: type,
        examinedAt: examinedAt,
        laboratoryName: laboratoryName,
        findings: findings,
        status: status,
      );
      final index = _items.indexWhere((e) => e.id == examinationId);
      if (index != -1) {
        _items[index] = updated;
      }
      return updated;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> deleteExamination(int examinationId) async {
    if (_selectedPatientId == null) return;

    _loading = true;
    notifyListeners();

    try {
      await _service.delete(_selectedPatientId!, examinationId);
      _items.removeWhere((e) => e.id == examinationId);
      _total = (_total - 1).clamp(0, 999999);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<PatientMedia> addAttachment(
    int examinationId, {
    required List<int> bytes,
    required String filename,
    String? title,
    String? description,
  }) async {
    if (_selectedPatientId == null) {
      throw Exception('No hay un paciente seleccionado.');
    }

    final media = await _service.addFile(
      _selectedPatientId!,
      examinationId,
      bytes: bytes,
      filename: filename,
      title: title,
      description: description,
    );

    // Refresh the specific examination in the list
    final refreshed = await _service.get(_selectedPatientId!, examinationId);
    final index = _items.indexWhere((e) => e.id == examinationId);
    if (index != -1) {
      _items[index] = refreshed;
      notifyListeners();
    }

    return media;
  }

  Future<void> removeAttachment(int examinationId, int fileId) async {
    if (_selectedPatientId == null) return;

    await _service.removeFile(_selectedPatientId!, examinationId, fileId);

    final refreshed = await _service.get(_selectedPatientId!, examinationId);
    final index = _items.indexWhere((e) => e.id == examinationId);
    if (index != -1) {
      _items[index] = refreshed;
      notifyListeners();
    }
  }
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/patient_media.dart';
import '../services/patient_media_service.dart';

class PatientMediaProvider extends ChangeNotifier {
  final PatientMediaService _service;

  PatientMediaProvider({PatientMediaService? patientMediaService})
      : _service = patientMediaService ?? PatientMediaService();

  Timer? _searchDebounce;

  int? _selectedPatientId;
  List<PatientMedia> _items = [];
  bool _loading = false;
  String? _categoryFilter;
  String? _evolutionStageFilter;
  String _search = '';
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;

  int? get selectedPatientId => _selectedPatientId;
  List<PatientMedia> get items => _items;
  bool get loading => _loading;
  String? get categoryFilter => _categoryFilter;
  String? get evolutionStageFilter => _evolutionStageFilter;
  String get search => _search;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;

  int get totalRx => _items.where((m) => m.isRx).length;
  int get totalSkinLesions => _items.where((m) => m.isSkinLesion).length;
  int get totalVideos => _items.where((m) => m.isVideo).length;
  int get totalPhotos => _items.where((m) => m.isClinicalPhoto).length;

  List<PatientMedia> get beforeTreatmentPhotos =>
      _items.where((m) => m.isBeforeTreatment && m.isImage).toList();
  List<PatientMedia> get afterTreatmentPhotos =>
      _items.where((m) => m.isAfterTreatment && m.isImage).toList();

  void setPatient(int patientId) {
    if (_selectedPatientId != patientId) {
      _selectedPatientId = patientId;
      _items = [];
      fetchMedia();
    }
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    fetchMedia();
  }

  void setEvolutionStageFilter(String? stage) {
    _evolutionStageFilter = stage;
    fetchMedia();
  }

  void setSearch(String query) {
    _search = query;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      fetchMedia();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> fetchMedia({int page = 1}) async {
    if (_selectedPatientId == null) return;

    _loading = true;
    notifyListeners();

    try {
      final paged = await _service.list(
        _selectedPatientId!,
        category: _categoryFilter,
        evolutionStage: _evolutionStageFilter,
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

  Future<PatientMedia> uploadMedia({
    List<int>? bytes,
    String? filePath,
    required String filename,
    required String category,
    String? title,
    String? description,
    String? evolutionStage,
  }) async {
    if (_selectedPatientId == null) {
      throw Exception('No hay un paciente seleccionado.');
    }

    _loading = true;
    notifyListeners();

    try {
      final uploaded = await _service.upload(
        _selectedPatientId!,
        bytes: bytes,
        filePath: filePath,
        filename: filename,
        category: category,
        title: title,
        description: description,
        evolutionStage: evolutionStage,
      );
      _items.insert(0, uploaded);
      _total++;
      return uploaded;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<PatientMedia> updateMedia(
    int fileId, {
    String? category,
    String? title,
    String? description,
    String? evolutionStage,
  }) async {
    if (_selectedPatientId == null) {
      throw Exception('No hay un paciente seleccionado.');
    }

    _loading = true;
    notifyListeners();

    try {
      final updated = await _service.update(
        _selectedPatientId!,
        fileId,
        category: category,
        title: title,
        description: description,
        evolutionStage: evolutionStage,
      );
      final index = _items.indexWhere((m) => m.id == fileId);
      if (index != -1) {
        _items[index] = updated;
      }
      return updated;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> removeMedia(int fileId) async {
    if (_selectedPatientId == null) return;

    _loading = true;
    notifyListeners();

    try {
      await _service.delete(_selectedPatientId!, fileId);
      _items.removeWhere((m) => m.id == fileId);
      _total = (_total - 1).clamp(0, 999999);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}

import 'package:flutter/foundation.dart';
import '../models/prescription_template.dart';
import '../services/prescription_template_service.dart';

class TemplatesProvider extends ChangeNotifier {
  final PrescriptionTemplateService _templateService;

  TemplatesProvider({PrescriptionTemplateService? templateService})
      : _templateService = templateService ?? PrescriptionTemplateService();

  List<PrescriptionTemplate> _items = [];
  bool _loading = false;

  List<PrescriptionTemplate> get items => _items;
  bool get loading => _loading;

  Future<void> fetchTemplates() async {
    _loading = true;
    notifyListeners();

    try {
      _items = await _templateService.list();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<PrescriptionTemplate> loadTemplate(int id) async {
    final existing = _items.where((t) => t.id == id).toList();
    if (existing.isNotEmpty) return existing.first;

    _loading = true;
    notifyListeners();

    try {
      return await _templateService.get(id);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> saveTemplate(int? id, PrescriptionTemplate template) async {
    _loading = true;
    notifyListeners();

    try {
      if (id != null) {
        await _templateService.update(id, template);
      } else {
        await _templateService.create(template);
      }
      await fetchTemplates();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> removeTemplate(int id) async {
    _loading = true;
    notifyListeners();

    try {
      await _templateService.delete(id);
      _items = _items.where((t) => t.id != id).toList();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/prescription_statistics.dart';
import '../services/statistics_service.dart';

enum StatPeriod {
  days30,
  days90,
  year,
  all,
}

class StatisticsProvider extends ChangeNotifier {
  final StatisticsService _service;

  StatisticsProvider({StatisticsService? statisticsService})
      : _service = statisticsService ?? StatisticsService();

  StatisticsOverview _overview = StatisticsOverview.empty;
  List<MedicamentStat> _medicaments = [];
  List<BrandStat> _brands = [];
  List<LaboratoryStat> _laboratories = [];
  List<PatientStat> _patients = [];
  List<TimelineStat> _timeline = [];

  StatPeriod _period = StatPeriod.all;
  bool _isLoading = false;
  String? _error;

  StatisticsOverview get overview => _overview;
  List<MedicamentStat> get medicaments => _medicaments;
  List<BrandStat> get brands => _brands;
  List<LaboratoryStat> get laboratories => _laboratories;
  List<PatientStat> get patients => _patients;
  List<TimelineStat> get timeline => _timeline;

  StatPeriod get period => _period;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setPeriod(StatPeriod newPeriod) {
    if (_period == newPeriod) return;
    _period = newPeriod;
    fetchStatistics();
  }

  (String?, String?) _getDateRange() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd');
    final to = formatter.format(now);

    switch (_period) {
      case StatPeriod.days30:
        return (formatter.format(now.subtract(const Duration(days: 30))), to);
      case StatPeriod.days90:
        return (formatter.format(now.subtract(const Duration(days: 90))), to);
      case StatPeriod.year:
        return (formatter.format(DateTime(now.year, 1, 1)), to);
      case StatPeriod.all:
        return (null, null);
    }
  }

  Future<void> fetchOverview() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final (from, to) = _getDateRange();
      _overview = await _service.getOverview(from: from, to: to);
    } catch (e) {
      _error = 'Error cargando resumen: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchStatistics() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final (from, to) = _getDateRange();

      final results = await Future.wait([
        _service.getOverview(from: from, to: to),
        _service.getByMedicament(limit: 10, from: from, to: to),
        _service.getByBrand(limit: 10, from: from, to: to),
        _service.getByLaboratory(limit: 10, from: from, to: to),
        _service.getByPatient(limit: 10, from: from, to: to),
        _service.getTimeline(from: from, to: to),
      ]);

      _overview = results[0] as StatisticsOverview;
      _medicaments = results[1] as List<MedicamentStat>;
      _brands = results[2] as List<BrandStat>;
      _laboratories = results[3] as List<LaboratoryStat>;
      _patients = results[4] as List<PatientStat>;
      _timeline = results[5] as List<TimelineStat>;
    } catch (e) {
      _error = 'Error cargando estadísticas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

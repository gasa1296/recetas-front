import 'dart:async';
import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../services/patient_service.dart';

class PatientSelector extends StatefulWidget {
  final Patient? selectedPatient;
  final String initialIdentification;
  final ValueChanged<Patient> onSelected;
  final ValueChanged<String> onIdentificationChanged;
  final FormFieldValidator<String>? validator;

  const PatientSelector({
    super.key,
    this.selectedPatient,
    this.initialIdentification = '',
    required this.onSelected,
    required this.onIdentificationChanged,
    this.validator,
  });

  @override
  State<PatientSelector> createState() => _PatientSelectorState();
}

class _PatientSelectorState extends State<PatientSelector> {
  final _controller = TextEditingController();
  final _service = PatientService();
  final _scrollController = ScrollController();
  List<Patient> _results = [];
  bool _showDropdown = false;
  Timer? _debounce;
  int _page = 1;
  int _lastPage = 1;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialIdentification;
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant PatientSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIdentification != oldWidget.initialIdentification &&
        widget.initialIdentification != _controller.text) {
      _controller.text = widget.initialIdentification;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 40) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _lastPage) return;
    _loadingMore = true;

    try {
      final result = await _service.list(queryParams: {
        'search': _controller.text,
        'page': '${_page + 1}',
      });
      if (!mounted) return;
      setState(() {
        _page = result.meta.currentPage;
        _lastPage = result.meta.lastPage;
        final seen = _results.map((p) => p.id).toSet();
        _results = [..._results, ...result.items.where((p) => !seen.contains(p.id))];
      });
    } catch (_) {
    } finally {
      _loadingMore = false;
    }
  }

  void _onInputChanged(String value) {
    widget.onIdentificationChanged(value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (value.isEmpty) {
        setState(() {
          _results = [];
          _showDropdown = false;
        });
        return;
      }
      try {
        final result = await _service.list(queryParams: {'search': value});
        if (mounted) {
          setState(() {
            _results = result.items;
            _page = result.meta.currentPage;
            _lastPage = result.meta.lastPage;
            _showDropdown = result.items.isNotEmpty;
          });
        }
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasMore = _page < _lastPage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Identificación (Buscar/Nuevo) *',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: _controller,
          onChanged: _onInputChanged,
          onTap: () => setState(() => _showDropdown = _results.isNotEmpty),
          validator: widget.validator ?? (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
          decoration: const InputDecoration(
            hintText: 'Escriba la identificación para buscar o crear...',
          ),
        ),
        if (_showDropdown && _results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 240),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: _results.length + (hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= _results.length) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                final p = _results[index];
                return InkWell(
                  onTap: () {
                    widget.onSelected(p);
                    setState(() {
                      _controller.text = p.identification;
                      _showDropdown = false;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Text(
                      '${p.firstName} ${p.lastName}: ${p.identification}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

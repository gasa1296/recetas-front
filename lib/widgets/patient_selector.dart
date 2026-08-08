import 'dart:async';
import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../services/patient_service.dart';

class PatientSelector extends StatefulWidget {
  final Patient? selectedPatient;
  final String initialIdentification;
  final ValueChanged<Patient> onSelected;
  final ValueChanged<String> onIdentificationChanged;

  const PatientSelector({
    super.key,
    this.selectedPatient,
    this.initialIdentification = '',
    required this.onSelected,
    required this.onIdentificationChanged,
  });

  @override
  State<PatientSelector> createState() => _PatientSelectorState();
}

class _PatientSelectorState extends State<PatientSelector> {
  final _controller = TextEditingController();
  final _service = PatientService();
  List<Patient> _results = [];
  bool _showDropdown = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialIdentification;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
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
        final results = await _service.list(queryParams: {'search': value});
        if (mounted) {
          setState(() {
            _results = results;
            _showDropdown = results.isNotEmpty;
          });
        }
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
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
          decoration: const InputDecoration(
            hintText: 'Escriba la identificación para buscar o crear...',
          ),
        ),
        if (_showDropdown && _results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 200),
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
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: _results.length,
              itemBuilder: (context, index) {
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

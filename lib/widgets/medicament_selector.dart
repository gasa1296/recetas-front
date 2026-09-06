import 'dart:async';
import 'package:flutter/material.dart';
import '../models/medicament.dart';
import '../services/medicament_service.dart';

class MedicamentSelector extends StatefulWidget {
  final ValueChanged<Medicament> onSelected;

  const MedicamentSelector({super.key, required this.onSelected});

  @override
  State<MedicamentSelector> createState() => _MedicamentSelectorState();
}

class _MedicamentSelectorState extends State<MedicamentSelector> {
  final _controller = TextEditingController();
  final _service = MedicamentService();
  List<Medicament> _results = [];
  bool _showDropdown = false;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onInputChanged(String value) {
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
            _showDropdown = true;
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
          'Buscar medicamento para agregar...',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: _controller,
          onChanged: _onInputChanged,
          onTap: () => setState(() => _showDropdown = _results.isNotEmpty),
          decoration: const InputDecoration(
            hintText: 'Buscar medicamento...',
          ),
        ),
        if (_showDropdown)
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
            child: _results.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('No se encontraron medicamentos', style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final m = _results[index];
                      return InkWell(
                        onTap: () {
                          widget.onSelected(m);
                          _controller.clear();
                          setState(() {
                            _results = [];
                            _showDropdown = false;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Text(
                            '${m.activeIngredient} ${m.type} ${m.concentration}',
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

import 'dart:async';
import 'package:flutter/material.dart';
import '../config/theme.dart';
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
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Buscar medicamento para agregar...',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: palette.textPrimary),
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
              color: palette.surface,
              border: Border.all(color: palette.border),
              borderRadius: BorderRadius.circular(6),
            ),
            child: _results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('No se encontraron medicamentos', style: TextStyle(color: palette.textSecondary)),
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

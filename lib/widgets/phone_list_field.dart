import 'package:flutter/material.dart';

class PhoneListField extends StatefulWidget {
  final List<String> phones;
  final ValueChanged<List<String>> onChanged;
  final String? label;

  const PhoneListField({
    super.key,
    required this.phones,
    required this.onChanged,
    this.label,
  });

  @override
  State<PhoneListField> createState() => _PhoneListFieldState();
}

class _PhoneListFieldState extends State<PhoneListField> {
  late List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    _controllers = widget.phones.map((p) => TextEditingController(text: p)).toList();
  }

  @override
  void didUpdateWidget(PhoneListField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controllers.length != widget.phones.length ||
        !_listsEqual(_controllers.map((c) => c.text).toList(), widget.phones)) {
      for (final c in _controllers) {
        c.dispose();
      }
      _initControllers();
    }
  }

  bool _listsEqual(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              widget.label!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
              ),
            ),
          ),
        ..._controllers.asMap().entries.map((entry) {
          final i = entry.key;
          final controller = entry.value;
          return Padding(
            key: ObjectKey(controller),
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    onChanged: (val) {
                      final updated = _controllers.map((c) => c.text).toList();
                      widget.onChanged(updated);
                    },
                    decoration: const InputDecoration(
                      hintText: 'Número de teléfono',
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.close, size: 18, color: Colors.red),
                  onPressed: () {
                    final updated = _controllers.map((c) => c.text).toList()..removeAt(i);
                    widget.onChanged(updated);
                  },
                ),
              ],
            ),
          );
        }),
        TextButton.icon(
          onPressed: () {
            final updated = _controllers.map((c) => c.text).toList()..add('');
            widget.onChanged(updated);
          },
          icon: const Icon(Icons.add, size: 16),
          label: const Text('+ Agregar teléfono'),
        ),
      ],
    );
  }
}

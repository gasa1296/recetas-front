import 'package:flutter/material.dart';

class PhoneListField extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              label!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
              ),
            ),
          ),
        ...phones.asMap().entries.map((entry) {
          final i = entry.key;
          final phone = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: phone,
                    onChanged: (val) {
                      final updated = List<String>.from(phones);
                      updated[i] = val;
                      onChanged(updated);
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
                    final updated = List<String>.from(phones);
                    updated.removeAt(i);
                    onChanged(updated);
                  },
                ),
              ],
            ),
          );
        }),
        TextButton.icon(
          onPressed: () {
            final updated = List<String>.from(phones);
            updated.add('');
            onChanged(updated);
          },
          icon: const Icon(Icons.add, size: 16),
          label: const Text('+ Agregar teléfono'),
        ),
      ],
    );
  }
}

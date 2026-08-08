import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/room.dart';
import '../../providers/rooms_provider.dart';
import '../../widgets/phone_list_field.dart';

class RoomsFormScreen extends StatefulWidget {
  final int? id;

  const RoomsFormScreen({super.key, this.id});

  @override
  State<RoomsFormScreen> createState() => _RoomsFormScreenState();
}

class _RoomsFormScreenState extends State<RoomsFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late Room _form;
  bool _loading = false;
  String _error = '';
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _form = Room(name: '', identification: '', zip: '', address: '', phone: []);
    _loadData();
  }

  Future<void> _loadData() async {
    if (widget.id != null) {
      setState(() => _loading = true);
      try {
        final room = await context.read<RoomsProvider>().loadRoom(widget.id!);
        setState(() {
          _form = room;
          _initialized = true;
        });
      } finally {
        setState(() => _loading = false);
      }
    } else {
      setState(() => _initialized = true);
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      await context.read<RoomsProvider>().saveRoom(widget.id, _form);
      if (mounted) context.go('/rooms');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized || _loading && _form.name.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.id != null ? 'Editar consultorio' : 'Crear consultorio',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
        ),
        const SizedBox(height: 24),
        Container(
          constraints: const BoxConstraints(maxWidth: 700),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_error.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.brandError.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(_error, style: const TextStyle(color: AppTheme.brandError, fontSize: 13)),
                  ),
                _buildField('Nombre *', TextFormField(
                  initialValue: _form.name,
                  onChanged: (v) => _form = _form.copyWith(name: v),
                  validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                )),
                const SizedBox(height: 16),
                _buildField('Identificación *', TextFormField(
                  initialValue: _form.identification,
                  onChanged: (v) => _form = _form.copyWith(identification: v),
                  validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                )),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildField('Código postal', TextFormField(
                        initialValue: _form.zip,
                        onChanged: (v) => _form = _form.copyWith(zip: v),
                      )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField('Dirección', TextFormField(
                        initialValue: _form.address,
                        onChanged: (v) => _form = _form.copyWith(address: v),
                      )),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                PhoneListField(
                  label: 'Teléfono',
                  phones: _form.phone,
                  onChanged: (v) => setState(() => _form = _form.copyWith(phone: v)),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _handleSubmit,
                        child: Text(_loading ? 'Guardando...' : 'Guardar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: () => context.go('/rooms'),
                      child: const Text('Cancelar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildField(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151))),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

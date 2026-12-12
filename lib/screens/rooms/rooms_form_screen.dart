import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/room.dart';
import '../../providers/rooms_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/phone_list_field.dart';
import '../../widgets/api_error_banner.dart';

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
  Map<String, List<String>> _fieldErrors = {};
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _form = Room(name: '', identification: '', zip: '', address: '', phone: []);
    _initialized = widget.id == null;
    if (widget.id != null) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final room = await context.read<RoomsProvider>().loadRoom(widget.id!);
      if (mounted) {
        setState(() {
          _form = room;
          _initialized = true;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      await context.read<RoomsProvider>().saveRoom(widget.id, _form);
      if (mounted) context.go('/rooms');
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _fieldErrors = e.fieldErrors;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized || _loading && _form.name.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final isEditing = widget.id != null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isEditing),
          const SizedBox(height: 24),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 750),
              child: _buildFormCard(isEditing),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isEditing) {
    final palette = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 650;

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'GESTIÓN DE INFRAESTRUCTURA',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isEditing ? 'Editar Consultorio' : 'Nuevo Consultorio',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: palette.primary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.go('/rooms'),
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Volver',
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'GESTIÓN DE INFRAESTRUCTURA',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEditing ? 'Editar Consultorio' : 'Nuevo Consultorio',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: palette.primary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Define el nombre, código y dirección física para los encabezados de recetas y agenda de citas.',
                            style: TextStyle(fontSize: 13, color: palette.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        context.go('/rooms');
                      },
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: const Text('Volver a la lista'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFormCard(bool isEditing) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final nameField = _buildField(
          'Nombre del Consultorio / Sala *',
          TextFormField(
            initialValue: _form.name,
            decoration: InputDecoration(
              hintText: 'Ej. Consultorio 104 - Torre Médica A',
              errorText: _fieldErrors['name']?.firstOrNull,
            ),
            onChanged: (v) {
              _form = _form.copyWith(name: v);
              if (_fieldErrors.containsKey('name')) {
                setState(() => _fieldErrors.remove('name'));
              }
            },
            validator: (v) => v == null || v.trim().isEmpty ? 'El nombre es obligatorio' : null,
          ),
        );

        final codeField = _buildField(
          'Código o Identificación *',
          TextFormField(
            initialValue: _form.identification,
            decoration: InputDecoration(
              hintText: 'Ej. SALA-01 o CONS-104',
              errorText: _fieldErrors['identification']?.firstOrNull,
            ),
            onChanged: (v) {
              _form = _form.copyWith(identification: v);
              if (_fieldErrors.containsKey('identification')) {
                setState(() => _fieldErrors.remove('identification'));
              }
            },
            validator: (v) => v == null || v.trim().isEmpty ? 'La identificación es obligatoria' : null,
          ),
        );

        final zipField = _buildField(
          'Código Postal',
          TextFormField(
            initialValue: _form.zip,
            decoration: InputDecoration(
              hintText: 'Ej. 1010',
              errorText: _fieldErrors['zip']?.firstOrNull,
            ),
            onChanged: (v) {
              _form = _form.copyWith(zip: v);
              if (_fieldErrors.containsKey('zip')) {
                setState(() => _fieldErrors.remove('zip'));
              }
            },
          ),
        );

        final addressField = _buildField(
          'Dirección Física',
          TextFormField(
            initialValue: _form.address,
            decoration: InputDecoration(
              hintText: 'Ej. Av. Principal, Edif. Centro Clínico, Piso 1',
              errorText: _fieldErrors['address']?.firstOrNull,
            ),
            onChanged: (v) {
              _form = _form.copyWith(address: v);
              if (_fieldErrors.containsKey('address')) {
                setState(() => _fieldErrors.remove('address'));
              }
            },
          ),
        );

        final palette = context.palette;

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 28),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_error.isNotEmpty)
                  ApiErrorBanner(
                    error: _error,
                    onDismiss: () => setState(() => _error = ''),
                  ),

                if (isMobile) ...[
                  nameField,
                  const SizedBox(height: 14),
                  codeField,
                  const SizedBox(height: 14),
                  zipField,
                  const SizedBox(height: 14),
                  addressField,
                ] else ...[
                  Row(
                    children: [
                      Expanded(child: nameField),
                      const SizedBox(width: 16),
                      Expanded(child: codeField),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      SizedBox(width: 180, child: zipField),
                      const SizedBox(width: 16),
                      Expanded(child: addressField),
                    ],
                  ),
                ],
                const SizedBox(height: 18),

            PhoneListField(
              label: 'Teléfonos de Contacto del Consultorio',
              phones: _form.phone,
              onChanged: (v) => setState(() => _form = _form.copyWith(phone: v)),
            ),

            const SizedBox(height: 28),
            const Divider(height: 1),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    context.go('/rooms');
                  },
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _loading ? null : _handleSubmit,
                  icon: _loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: Text(isEditing ? 'Guardar Cambios' : 'Crear Consultorio'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.palette.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  },
);
}

  Widget _buildField(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.palette.primary),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

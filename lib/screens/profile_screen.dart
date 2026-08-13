import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../models/profile.dart';
import '../models/specialty.dart';
import '../providers/auth_provider.dart';
import '../widgets/phone_list_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Profile _form;
  bool _loading = false;
  String _success = '';
  String _error = '';

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _form = auth.user != null
        ? Profile(
            firstName: auth.user!.firstName,
            lastName: auth.user!.lastName,
            identification: auth.user!.identification,
            email: auth.user!.email,
            phone: List<String>.from(auth.user!.phone),
            specialty: auth.user!.specialty ??
                Specialty(
                  name: '',
                  identification: SpecialtyIdentification(),
                ),
          )
        : Profile(
            firstName: '',
            lastName: '',
            identification: '',
            email: '',
            phone: [],
            specialty: Specialty(
              name: '',
              identification: SpecialtyIdentification(),
            ),
          );
  }

  Future<void> _handleUpdate() async {
    setState(() {
      _loading = true;
      _success = '';
      _error = '';
    });

    try {
      await context.read<AuthProvider>().updateProfile(_form.toJson());
      setState(() => _success = 'Perfil actualizado correctamente');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Perfil',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.brandPrimary,
            ),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_success.isNotEmpty)
                  _buildAlert(_success, Colors.green),
                if (_error.isNotEmpty)
                  _buildAlert(_error, AppTheme.brandError),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        'Nombre',
                        TextFormField(
                          initialValue: _form.firstName,
                          onChanged: (v) => _form = _form.copyWith(firstName: v),
                          validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField(
                        'Apellido',
                        TextFormField(
                          initialValue: _form.lastName,
                          onChanged: (v) => _form = _form.copyWith(lastName: v),
                          validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField(
                        'Identificación',
                        TextFormField(
                          initialValue: _form.identification,
                          onChanged: (v) => _form = _form.copyWith(identification: v),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        'Correo electrónico',
                        TextFormField(
                          initialValue: _form.email,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (v) => _form = _form.copyWith(email: v),
                          validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: PhoneListField(
                        label: 'Teléfono',
                        phones: _form.phone,
                        onChanged: (v) => setState(() => _form = _form.copyWith(phone: v)),
                      ),
                    ),
                  ],
                ),
                if (_form.specialty != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.only(top: 16),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppTheme.brandBorder)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Especialidad',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildField(
                                'Nombre de la especialidad',
                                TextFormField(
                                  initialValue: _form.specialty!.name,
                                  onChanged: (v) {
                                    setState(() {
                                      _form = _form.copyWith(
                                        specialty: Specialty(
                                          id: _form.specialty!.id,
                                          name: v,
                                          identification: _form.specialty!.identification,
                                        ),
                                      );
                                    });
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildField(
                                'Registro MPPS',
                                TextFormField(
                                  initialValue: _form.specialty!.identification.medicRegistration,
                                  onChanged: (v) {
                                    setState(() {
                                      _form = _form.copyWith(
                                        specialty: Specialty(
                                          id: _form.specialty!.id,
                                          name: _form.specialty!.name,
                                          identification: SpecialtyIdentification(
                                            medicSociety: _form.specialty!.identification.medicSociety,
                                            medicRegistration: v,
                                          ),
                                        ),
                                      );
                                    });
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildField(
                                'Registro Colegio de Médicos',
                                TextFormField(
                                  initialValue: _form.specialty!.identification.medicSociety,
                                  onChanged: (v) {
                                    setState(() {
                                      _form = _form.copyWith(
                                        specialty: Specialty(
                                          id: _form.specialty!.id,
                                          name: _form.specialty!.name,
                                          identification: SpecialtyIdentification(
                                            medicSociety: v,
                                            medicRegistration: _form.specialty!.identification.medicRegistration,
                                          ),
                                        ),
                                      );
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                ),
              ],
              const SizedBox(height: 20),
                SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _handleUpdate,
                    child: Text(_loading ? 'Guardando...' : 'Guardar cambios'),
                  ),
                ),
              ],
            ),
          ),
        ),
        ],
      ),
    );
  }

  Widget _buildField(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }

  Widget _buildAlert(String message, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(message, style: TextStyle(color: color, fontSize: 13)),
    );
  }
}

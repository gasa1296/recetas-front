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
      setState(() => _success = 'Perfil y credenciales actualizadas correctamente');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final initials = '${_form.firstName.isNotEmpty ? _form.firstName[0].toUpperCase() : ''}${_form.lastName.isNotEmpty ? _form.lastName[0].toUpperCase() : ''}';
    final fullName = '${_form.firstName} ${_form.lastName}'.trim();
    final specialtyName = _form.specialty?.name.isNotEmpty == true ? _form.specialty!.name : 'Médico General / Especialista';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Header de Perfil Médico
        _buildHeroBanner(initials, fullName, specialtyName),
        const SizedBox(height: 24),

        if (_success.isNotEmpty) _buildAlert(_success, AppTheme.brandSuccess, Icons.check_circle_outline),
        if (_error.isNotEmpty) _buildAlert(_error, AppTheme.brandError, Icons.error_outline),

        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 900;
            return isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          children: [
                            _buildPersonalInfoCard(),
                            const SizedBox(height: 24),
                            _buildSpecialtyCard(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            _buildSecurityCard(),
                            const SizedBox(height: 24),
                            _buildSaveActionCard(),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _buildPersonalInfoCard(),
                      const SizedBox(height: 24),
                      _buildSpecialtyCard(),
                      const SizedBox(height: 24),
                      _buildSecurityCard(),
                      const SizedBox(height: 24),
                      _buildSaveActionCard(),
                    ],
                  );
          },
        ),
      ],
    );
  }

  Widget _buildHeroBanner(String initials, String fullName, String specialtyName) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.12),
            child: Text(
              initials.isNotEmpty ? initials : 'DR',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.brandAccent,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      fullName.isNotEmpty ? fullName : 'Doctor',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.brandPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.brandSuccess.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified, size: 14, color: AppTheme.brandSuccess),
                          SizedBox(width: 4),
                          Text(
                            'Médico Certificado',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.brandSuccess,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  specialtyName,
                  style: const TextStyle(fontSize: 14, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.email_outlined, size: 14, color: AppTheme.brandSecondary),
                    const SizedBox(width: 6),
                    Text(
                      _form.email,
                      style: const TextStyle(fontSize: 12, color: AppTheme.brandSecondary),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.badge_outlined, size: 14, color: AppTheme.brandSecondary),
                    const SizedBox(width: 6),
                    Text(
                      'C.I.: ${_form.identification}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.brandSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person_outline, color: AppTheme.brandAccent, size: 20),
              SizedBox(width: 8),
              Text(
                'Datos Personales y de Contacto',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildField(
                  'Nombre',
                  TextFormField(
                    initialValue: _form.firstName,
                    decoration: const InputDecoration(hintText: 'Ej. Pauline'),
                    onChanged: (v) => _form = _form.copyWith(firstName: v),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildField(
                  'Apellido',
                  TextFormField(
                    initialValue: _form.lastName,
                    decoration: const InputDecoration(hintText: 'Ej. Bergstrom'),
                    onChanged: (v) => _form = _form.copyWith(lastName: v),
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
                  'Cédula / Identificación',
                  TextFormField(
                    initialValue: _form.identification,
                    decoration: const InputDecoration(hintText: 'Ej. V-12345678'),
                    onChanged: (v) => _form = _form.copyWith(identification: v),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildField(
                  'Correo Electrónico',
                  TextFormField(
                    initialValue: _form.email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(hintText: 'correo@ejemplo.com'),
                    onChanged: (v) => _form = _form.copyWith(email: v),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          PhoneListField(
            label: 'Teléfonos de Contacto',
            phones: _form.phone,
            onChanged: (v) => setState(() => _form = _form.copyWith(phone: v)),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialtyCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.medical_services_outlined, color: AppTheme.brandAccent, size: 20),
              SizedBox(width: 8),
              Text(
                'Especialidad Médica y Colegiatura',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildField(
            'Nombre de la Especialidad',
            TextFormField(
              initialValue: _form.specialty?.name ?? '',
              decoration: const InputDecoration(hintText: 'Ej. Pediatría, Medicina Interna, Cardiología'),
              onChanged: (v) {
                setState(() {
                  _form = _form.copyWith(
                    specialty: Specialty(
                      id: _form.specialty?.id,
                      name: v,
                      identification: _form.specialty?.identification ?? SpecialtyIdentification(),
                    ),
                  );
                });
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildField(
                  'Registro MPPS / Matrícula',
                  TextFormField(
                    initialValue: _form.specialty?.identification.medicRegistration ?? '',
                    decoration: const InputDecoration(hintText: 'Ej. 758056'),
                    onChanged: (v) {
                      setState(() {
                        _form = _form.copyWith(
                          specialty: Specialty(
                            id: _form.specialty?.id,
                            name: _form.specialty?.name ?? '',
                            identification: SpecialtyIdentification(
                              medicSociety: _form.specialty?.identification.medicSociety ?? '',
                              medicRegistration: v,
                            ),
                          ),
                        );
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildField(
                  'Colegio de Médicos / Sociedad',
                  TextFormField(
                    initialValue: _form.specialty?.identification.medicSociety ?? '',
                    decoration: const InputDecoration(hintText: 'Ej. 136550'),
                    onChanged: (v) {
                      setState(() {
                        _form = _form.copyWith(
                          specialty: Specialty(
                            id: _form.specialty?.id,
                            name: _form.specialty?.name ?? '',
                            identification: SpecialtyIdentification(
                              medicSociety: v,
                              medicRegistration: _form.specialty?.identification.medicRegistration ?? '',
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
    );
  }

  Widget _buildSecurityCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.security, color: Color(0xFF0284C7), size: 20),
              SizedBox(width: 8),
              Text(
                'Firma Digital y Certificado X.509',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, size: 18, color: AppTheme.brandSuccess),
                    SizedBox(width: 8),
                    Text(
                      'Certificado Activo y Válido',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF166534)),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'Todas las recetas emitidas son firmadas criptográficamente con algoritmo SHA-256 / RSA 2048 y selladas con timestamp.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF15803D)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Estándar Criptográfico', 'X.509 v3 / PKCS#12'),
          _buildInfoRow('Algoritmo de Hash', 'SHA-256 with RSA'),
          _buildInfoRow('Emisor', 'Sistema de Recetas Médicas CA'),
          _buildInfoRow('Verificación', 'QR Público y Hash Criptográfico'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary)),
        ],
      ),
    );
  }

  Widget _buildSaveActionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: _loading ? null : _handleUpdate,
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save_outlined, size: 18),
            label: Text(_loading ? 'Guardando cambios...' : 'Guardar Cambios'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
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
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _buildAlert(String message, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

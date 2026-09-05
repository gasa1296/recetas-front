import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/api_error_banner.dart';
import '../widgets/phone_list_field.dart';
import '../widgets/signature_pad_dialog.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Datos personales y de acceso
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _identificationController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  List<String> _phones = [];

  // Especialidad y credenciales sanitarias
  final _specialtyNameController = TextEditingController();
  final _medicRegistrationController = TextEditingController();
  final _medicSocietyController = TextEditingController();

  // Consultorio inicial (opcional)
  bool _includeRoom = false;
  final _roomNameController = TextEditingController();
  final _roomAddressController = TextEditingController();
  final _roomPhoneController = TextEditingController();

  // Firma manuscrita
  String? _savedSignature;

  // Estado UI
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String _error = '';

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _identificationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    _specialtyNameController.dispose();
    _medicRegistrationController.dispose();
    _medicSocietyController.dispose();
    _roomNameController.dispose();
    _roomAddressController.dispose();
    _roomPhoneController.dispose();
    super.dispose();
  }

  Uint8List? _safeDecodeBase64(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      String clean = raw.trim();
      if (clean.contains(',')) {
        clean = clean.split(',').last;
      }
      return base64Decode(clean);
    } catch (_) {
      return null;
    }
  }

  Future<void> _handleDrawSignature() async {
    final result = await showDialog<SignatureResult>(
      context: context,
      builder: (ctx) => SignaturePadDialog(
        isProfileSaveOnly: true,
        initialSavedSignature: _savedSignature,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _savedSignature = result.signature;
      });
    }
  }

  Future<void> _handleUploadSignatureImage() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg'],
      );

      if (file != null) {
        final bytes = await file.readAsBytes();
        final base64String = base64Encode(bytes);
        setState(() {
          _savedSignature = base64String;
        });
      }
    } catch (e) {
      setState(() => _error = 'Error al cargar imagen de firma: $e');
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final cleanedPhones = _phones.map((p) => p.trim()).where((p) => p.isNotEmpty).toList();

    final payload = <String, dynamic>{
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'identification': _identificationController.text.trim(),
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
      'password_confirmation': _passwordConfirmController.text,
      if (cleanedPhones.isNotEmpty) 'phone': cleanedPhones,
      'specialty': {
        'name': _specialtyNameController.text.trim(),
        'identification': {
          'medic_society': _medicSocietyController.text.trim(),
          'medic_registration': _medicRegistrationController.text.trim(),
        },
      },
      if (_savedSignature != null) 'saved_signature': _savedSignature,
      if (_includeRoom && _roomNameController.text.trim().isNotEmpty)
        'room': {
          'name': _roomNameController.text.trim(),
          if (_roomAddressController.text.trim().isNotEmpty)
            'address': _roomAddressController.text.trim(),
          if (_roomPhoneController.text.trim().isNotEmpty)
            'phone': [_roomPhoneController.text.trim()],
        },
    };

    setState(() {
      _error = '';
      _loading = true;
    });

    try {
      await context.read<AuthProvider>().register(payload);
      if (mounted) context.go('/');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.brandBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.brandPrimary),
          onPressed: () => context.go('/login'),
        ),
        title: const Text(
          'Registro de Médico',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.brandPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Iniciar sesión'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Banner informativo de registro
                    _buildHeaderCard(),
                    const SizedBox(height: 20),

                    if (_error.isNotEmpty) ...[
                      ApiErrorBanner(
                        error: _error,
                        onDismiss: () => setState(() => _error = ''),
                      ),
                      const SizedBox(height: 16),
                    ],                    // Sección 1: Datos Personales y de Acceso
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isMobile = constraints.maxWidth < 550;

                        final firstNameField = _buildFormField(
                          label: 'Nombres *',
                          child: TextFormField(
                            controller: _firstNameController,
                            textCapitalization: TextCapitalization.words,
                            validator: (v) =>
                                v == null || v.trim().isEmpty ? 'Ingresa tus nombres' : null,
                            decoration: const InputDecoration(hintText: 'Ej. Gregory'),
                          ),
                        );

                        final lastNameField = _buildFormField(
                          label: 'Apellidos *',
                          child: TextFormField(
                            controller: _lastNameController,
                            textCapitalization: TextCapitalization.words,
                            validator: (v) =>
                                v == null || v.trim().isEmpty ? 'Ingresa tus apellidos' : null,
                            decoration: const InputDecoration(hintText: 'Ej. House'),
                          ),
                        );

                        final identificationField = _buildFormField(
                          label: 'Cédula / Identificación *',
                          child: TextFormField(
                            controller: _identificationController,
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Ingresa tu documento de identidad'
                                : null,
                            decoration: const InputDecoration(hintText: 'Ej. V-12345678'),
                          ),
                        );

                        final emailField = _buildFormField(
                          label: 'Correo Electrónico *',
                          child: TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Ingresa tu correo';
                              }
                              if (!v.contains('@') || !v.contains('.')) {
                                return 'Ingresa un correo válido';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(hintText: 'doctor@ejemplo.com'),
                          ),
                        );

                        final passwordField = _buildFormField(
                          label: 'Contraseña *',
                          child: TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Ingresa una contraseña';
                              if (v.length < 8) return 'Mínimo 8 caracteres';
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Mínimo 8 caracteres',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                ),
                                onPressed: () =>
                                    setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                          ),
                        );

                        final confirmPasswordField = _buildFormField(
                          label: 'Confirmar Contraseña *',
                          child: TextFormField(
                            controller: _passwordConfirmController,
                            obscureText: _obscureConfirm,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Confirma tu contraseña';
                              if (v != _passwordController.text) {
                                return 'Las contraseñas no coinciden';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Repite la contraseña',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                ),
                                onPressed: () =>
                                    setState(() => _obscureConfirm = !_obscureConfirm),
                              ),
                            ),
                          ),
                        );

                        return _buildSectionCard(
                          icon: Icons.person_outline,
                          title: '1. Datos Personales y de Acceso',
                          subtitle: 'Información básica requerida para tu cuenta y recetas emitidas',
                          children: [
                            if (isMobile) ...[
                              firstNameField,
                              const SizedBox(height: 16),
                              lastNameField,
                              const SizedBox(height: 16),
                              identificationField,
                              const SizedBox(height: 16),
                              emailField,
                              const SizedBox(height: 16),
                              passwordField,
                              const SizedBox(height: 16),
                              confirmPasswordField,
                            ] else ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: firstNameField),
                                  const SizedBox(width: 16),
                                  Expanded(child: lastNameField),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: identificationField),
                                  const SizedBox(width: 16),
                                  Expanded(child: emailField),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: passwordField),
                                  const SizedBox(width: 16),
                                  Expanded(child: confirmPasswordField),
                                ],
                              ),
                            ],
                            const SizedBox(height: 16),
                            PhoneListField(
                              label: 'Teléfonos de Contacto',
                              phones: _phones,
                              onChanged: (updated) => setState(() => _phones = updated),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Sección 2: Especialidad y Credenciales Médicas
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isMobile = constraints.maxWidth < 550;
                        final mppsField = _buildFormField(
                          label: 'Registro MPPS / Matrícula (7 dígitos) *',
                          child: TextFormField(
                            controller: _medicRegistrationController,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Ingresa tu registro MPPS';
                              }
                              if (v.trim().length != 7 || int.tryParse(v.trim()) == null) {
                                return 'Debe tener exactamente 7 dígitos numéricos';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                              hintText: 'Ej. 7580561',
                            ),
                          ),
                        );

                        final societyField = _buildFormField(
                          label: 'Colegio de Médicos / Sociedad *',
                          child: TextFormField(
                            controller: _medicSocietyController,
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Ingresa tu colegiatura o sociedad'
                                : null,
                            decoration: const InputDecoration(
                              hintText: 'Ej. 136550 / CMD-2024',
                            ),
                          ),
                        );

                        return _buildSectionCard(
                          icon: Icons.medical_services_outlined,
                          title: '2. Especialidad y Credenciales Médicas',
                          subtitle:
                              'Aparecerán impresas en el encabezado oficial de todas tus recetas y récipes',
                          children: [
                            _buildFormField(
                              label: 'Nombre de la Especialidad *',
                              child: TextFormField(
                                controller: _specialtyNameController,
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Ingresa tu especialidad médica'
                                    : null,
                                decoration: const InputDecoration(
                                  hintText: 'Ej. Pediatría, Medicina Interna, Traumatología, etc.',
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (isMobile) ...[
                              mppsField,
                              const SizedBox(height: 16),
                              societyField,
                            ] else ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: mppsField),
                                  const SizedBox(width: 16),
                                  Expanded(child: societyField),
                                ],
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Sección 3: Firma Manuscrita (Opcional)
                    _buildSectionCard(
                      icon: Icons.draw_rounded,
                      title: '3. Firma Médica Manuscrita (Opcional)',
                      subtitle:
                          'Se estampará en los récipes emitidos. Si lo prefieres, puedes agregarla más tarde.',
                      children: [
                        if (_savedSignature != null) ...[
                          Container(
                            height: 120,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Center(
                              child: _safeDecodeBase64(_savedSignature) != null
                                  ? Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Image.memory(
                                        _safeDecodeBase64(_savedSignature)!,
                                        fit: BoxFit.contain,
                                      ),
                                    )
                                  : const Text('Firma registrada'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _loading ? null : _handleDrawSignature,
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text('Rehacer trazo'),
                              ),
                              OutlinedButton.icon(
                                onPressed: _loading ? null : _handleUploadSignatureImage,
                                icon: const Icon(Icons.upload_file, size: 16),
                                label: const Text('Cargar otra imagen'),
                              ),
                              TextButton.icon(
                                onPressed: () => setState(() => _savedSignature = null),
                                icon: const Icon(Icons.delete_outline,
                                    size: 16, color: AppTheme.brandError),
                                label: const Text('Quitar firma',
                                    style: TextStyle(color: AppTheme.brandError)),
                              ),
                            ],
                          ),
                        ] else ...[
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isCompact = constraints.maxWidth < 520;
                              final infoColumn = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Rúbrica para firma de recetas',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppTheme.brandPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Puedes trazarla con el mouse/pantalla táctil o cargar un archivo PNG transparente.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.brandTextSecondary,
                                    ),
                                  ),
                                ],
                              );

                              final buttons = Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: _loading ? null : _handleDrawSignature,
                                    icon: const Icon(Icons.draw_rounded, size: 16),
                                    label: const Text('Trazar'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.brandPrimary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _loading ? null : _handleUploadSignatureImage,
                                    icon: const Icon(Icons.upload_file, size: 16),
                                    label: const Text('Subir'),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                  ),
                                ],
                              );

                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppTheme.brandBorder),
                                ),
                                child: isCompact
                                    ? Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.history_edu_rounded,
                                                  size: 28, color: AppTheme.brandSecondary),
                                              const SizedBox(width: 12),
                                              Expanded(child: infoColumn),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          buttons,
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          const Icon(Icons.history_edu_rounded,
                                              size: 32, color: AppTheme.brandSecondary),
                                          const SizedBox(width: 16),
                                          Expanded(child: infoColumn),
                                          const SizedBox(width: 12),
                                          buttons,
                                        ],
                                      ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Sección 4: Consultorio Inicial (Opcional)
                    _buildSectionCard(
                      icon: Icons.local_hospital_outlined,
                      title: '4. Consultorio o Centro de Atención (Opcional)',
                      subtitle:
                          'Configura tu primer consultorio para asociarlo a tus recetas médicas de inmediato',
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Deseo registrar mi primer consultorio ahora',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Puedes agregar más consultorios más adelante en cualquier momento.',
                                    style: TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _includeRoom,
                              onChanged: (val) => setState(() => _includeRoom = val),
                            ),
                          ],
                        ),
                        if (_includeRoom) ...[
                          const Divider(height: 24),
                          _buildFormField(
                            label: 'Nombre de la Clínica o Consultorio *',
                            child: TextFormField(
                              controller: _roomNameController,
                              validator: (v) {
                                if (_includeRoom && (v == null || v.trim().isEmpty)) {
                                  return 'Ingresa el nombre del consultorio';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                hintText: 'Ej. Consultorio Médico San José / Clínica Metropolitana',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isMobile = constraints.maxWidth < 550;
                              final addressField = _buildFormField(
                                label: 'Dirección del Consultorio',
                                child: TextFormField(
                                  controller: _roomAddressController,
                                  decoration: const InputDecoration(
                                    hintText: 'Ej. Av. Principal con Calle 4, Piso 2, Cons. 204',
                                  ),
                                ),
                              );

                              final phoneField = _buildFormField(
                                label: 'Teléfono de Contacto',
                                child: TextFormField(
                                  controller: _roomPhoneController,
                                  decoration: const InputDecoration(
                                    hintText: 'Ej. 0212-5555555',
                                  ),
                                ),
                              );

                              if (isMobile) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    addressField,
                                    const SizedBox(height: 16),
                                    phoneField,
                                  ],
                                );
                              }

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 2, child: addressField),
                                  const SizedBox(width: 16),
                                  Expanded(flex: 1, child: phoneField),
                                ],
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Botón de Envío
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.brandAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _loading
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Registrando y generando certificado criptográfico...',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            )
                          : const Text(
                              'Completar Registro y Entrar al Sistema',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Enlace a Login
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            '¿Ya posees una cuenta médica registrada?',
                            style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
                          ),
                          TextButton(
                            onPressed: () => context.go('/login'),
                            child: const Text(
                              'Iniciar Sesión',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.brandAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.brandAccent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.badge_rounded, color: AppTheme.brandAccent, size: 28),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Alta Profesional de Médicos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.brandPrimary,
                      ),
                    ),
                    Badge(
                      label: Text('Oficial'),
                      backgroundColor: AppTheme.brandSuccess,
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  'Completa tu expediente profesional para acceder al módulo de emisión de récipes, gestión de citas y sellado con certificado digital X.509.',
                  style: TextStyle(fontSize: 12.5, color: AppTheme.brandTextSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.brandAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.brandPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary),
          ),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFormField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

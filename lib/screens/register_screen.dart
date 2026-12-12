import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/api_error_banner.dart';
import '../widgets/signature_pad_dialog.dart';
import 'auth/widgets/register_personal_section.dart';
import 'auth/widgets/register_professional_section.dart';
import 'auth/widgets/register_security_section.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _identificationController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  List<String> _phones = [];

  final _specialtyNameController = TextEditingController();
  final _medicRegistrationController = TextEditingController();
  final _medicSocietyController = TextEditingController();

  bool _includeRoom = false;
  final _roomNameController = TextEditingController();
  final _roomAddressController = TextEditingController();
  final _roomPhoneController = TextEditingController();

  String? _savedSignature;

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
      setState(() => _savedSignature = result.signature);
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
        if (mounted) {
          setState(() => _savedSignature = base64String);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Error al cargar imagen de firma: $e');
      }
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
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.primary),
          onPressed: () => context.go('/login'),
        ),
        title: Text(
          'Registro de Médico',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: palette.primary,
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
                    _buildHeaderCard(palette),
                    const SizedBox(height: 20),
                    if (_error.isNotEmpty) ...[
                      ApiErrorBanner(
                        error: _error,
                        onDismiss: () => setState(() => _error = ''),
                      ),
                      const SizedBox(height: 16),
                    ],
                    RegisterPersonalSection(
                      firstNameController: _firstNameController,
                      lastNameController: _lastNameController,
                      identificationController: _identificationController,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      passwordConfirmController: _passwordConfirmController,
                      obscurePassword: _obscurePassword,
                      obscureConfirm: _obscureConfirm,
                      phones: _phones,
                      onTogglePassword: () => setState(() => _obscurePassword = !_obscurePassword),
                      onToggleConfirm: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      onPhonesChanged: (updated) => setState(() => _phones = updated),
                    ),
                    const SizedBox(height: 20),
                    RegisterProfessionalSection(
                      specialtyNameController: _specialtyNameController,
                      medicRegistrationController: _medicRegistrationController,
                      medicSocietyController: _medicSocietyController,
                    ),
                    const SizedBox(height: 20),
                    RegisterSecuritySection(
                      savedSignature: _savedSignature,
                      decodedSignature: _safeDecodeBase64(_savedSignature),
                      loading: _loading,
                      onDrawSignature: _handleDrawSignature,
                      onUploadSignature: _handleUploadSignatureImage,
                      onClearSignature: () => setState(() => _savedSignature = null),
                    ),
                    const SizedBox(height: 20),
                    RegisterRoomSection(
                      includeRoom: _includeRoom,
                      roomNameController: _roomNameController,
                      roomAddressController: _roomAddressController,
                      roomPhoneController: _roomPhoneController,
                      onIncludeRoomChanged: (val) => setState(() => _includeRoom = val),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.accent,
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
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '¿Ya posees una cuenta médica registrada?',
                            style: TextStyle(fontSize: 13, color: palette.textSecondary),
                          ),
                          TextButton(
                            onPressed: () => context.go('/login'),
                            child: Text(
                              'Iniciar Sesión',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: palette.accent,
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

  Widget _buildHeaderCard(CreaMedPalette palette) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.badge_rounded, color: palette.accent, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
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
                        color: palette.primary,
                      ),
                    ),
                    Badge(
                      label: const Text('Oficial'),
                      backgroundColor: palette.success,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Completa tu expediente profesional para acceder al módulo de emisión de récipes, gestión de citas y sellado con certificado digital X.509.',
                  style: TextStyle(fontSize: 12.5, color: palette.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

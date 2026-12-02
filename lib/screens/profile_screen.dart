import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../models/profile.dart';
import '../models/specialty.dart';
import '../providers/auth_provider.dart';
import '../services/auth_storage.dart';
import '../widgets/phone_list_field.dart';
import '../widgets/signature_pad_dialog.dart';
import '../widgets/api_error_banner.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Profile _form;
  bool _loading = false;
  bool _hasPin = false;
  String _success = '';
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadPinStatus();
    final auth = context.read<AuthProvider>();
    _form = auth.user != null
        ? Profile(
            firstName: auth.user!.firstName,
            lastName: auth.user!.lastName,
            identification: auth.user!.identification,
            email: auth.user!.email,
            savedSignature: auth.user!.savedSignature,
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

  Future<void> _loadPinStatus() async {
    final pin = await SecureAuthStorage().getSignaturePin();
    if (mounted) {
      setState(() => _hasPin = pin != null && pin.isNotEmpty);
    }
  }

  Future<void> _configureSignaturePin() async {
    final pinController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Configurar PIN de Firma Médica'),
        content: TextField(
          controller: pinController,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 6,
          decoration: const InputDecoration(
            labelText: 'Nuevo PIN (4 a 6 dígitos)',
            hintText: 'Ej. 1234',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = pinController.text.trim();
              if (text.length >= 4 && int.tryParse(text) != null) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Guardar PIN'),
          ),
        ],
      ),
    );
    final entered = pinController.text.trim();
    pinController.dispose();

    if (saved == true && entered.length >= 4) {
      await SecureAuthStorage().saveSignaturePin(entered);
      if (mounted) {
        setState(() {
          _hasPin = true;
          _success = 'PIN de seguridad para firma médica guardado en almacenamiento cifrado.';
        });
      }
    }
  }

  Future<void> _removeSignaturePin() async {
    await SecureAuthStorage().clearSignaturePin();
    if (mounted) {
      setState(() {
        _hasPin = false;
        _success = 'PIN de firma médica eliminado.';
      });
    }
  }

  Future<void> _handleUpdate() async {
    setState(() {
      _loading = true;
      _success = '';
      _error = '';
    });

    try {
      await context.read<AuthProvider>().updateProfile(_form.toJson());
      if (mounted) setState(() => _success = 'Perfil y credenciales actualizadas correctamente');
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
        initialSavedSignature: _form.savedSignature,
      ),
    );

    if (result != null && mounted) {
      await _saveSignature(result.signature);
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
        await _saveSignature(base64String);
      }
    } catch (e) {
      setState(() => _error = 'Error al cargar imagen de firma: $e');
    }
  }

  Future<void> _saveSignature(String base64Sig) async {
    setState(() {
      _loading = true;
      _error = '';
      _success = '';
    });

    try {
      final auth = context.read<AuthProvider>();
      await auth.updateProfile({
        ..._form.toJson(),
        'saved_signature': base64Sig,
      });

      if (mounted) {
        setState(() {
          _form = auth.user ?? _form.copyWith(savedSignature: base64Sig);
          _success = 'Firma médica guardada con éxito en su perfil.';
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error al guardar firma: $e';
          _loading = false;
        });
      }
    }
  }

  Future<void> _handleDeleteSignature() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Firma Guardada'),
        content: const Text(
          '¿Está seguro de que desea eliminar su firma guardada? Deberá trazarla manualmente al emitir cada receta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandError,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() {
        _loading = true;
        _error = '';
        _success = '';
      });

      try {
        final auth = context.read<AuthProvider>();
        await auth.updateProfile({
          ..._form.toJson(),
          'saved_signature': null,
        });

        if (mounted) {
          setState(() {
            _form = auth.user ?? _form.copyWith(savedSignature: null);
            _success = 'Firma guardada eliminada con éxito.';
            _loading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _error = 'Error al eliminar firma: $e';
            _loading = false;
          });
        }
      }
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
        if (_error.isNotEmpty) ApiErrorBanner(error: _error, onDismiss: () => setState(() => _error = '')),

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
                            _buildSignatureCard(),
                            const SizedBox(height: 24),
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
                      _buildSignatureCard(),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final avatar = CircleAvatar(
          radius: isMobile ? 30 : 36,
          backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.12),
          child: Text(
            initials.isNotEmpty ? initials : 'DR',
            style: TextStyle(
              fontSize: isMobile ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.brandAccent,
            ),
          ),
        );

        final details = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  fullName.isNotEmpty ? fullName : 'Doctor',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.brandPrimary,
                  ),
                ),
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
            const SizedBox(height: 6),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.email_outlined, size: 14, color: AppTheme.brandSecondary),
                    const SizedBox(width: 6),
                    Text(
                      _form.email,
                      style: const TextStyle(fontSize: 12, color: AppTheme.brandSecondary),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
          ],
        );

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              avatar,
              SizedBox(width: isMobile ? 14 : 20),
              Expanded(child: details),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPersonalInfoCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 550;

        final firstNameField = _buildField(
          'Nombre',
          TextFormField(
            initialValue: _form.firstName,
            decoration: const InputDecoration(hintText: 'Ej. Pauline'),
            onChanged: (v) => _form = _form.copyWith(firstName: v),
          ),
        );

        final lastNameField = _buildField(
          'Apellido',
          TextFormField(
            initialValue: _form.lastName,
            decoration: const InputDecoration(hintText: 'Ej. Bergstrom'),
            onChanged: (v) => _form = _form.copyWith(lastName: v),
          ),
        );

        final idField = _buildField(
          'Cédula / Identificación',
          TextFormField(
            initialValue: _form.identification,
            decoration: const InputDecoration(hintText: 'Ej. V-12345678'),
            onChanged: (v) => _form = _form.copyWith(identification: v),
          ),
        );

        final emailField = _buildField(
          'Correo Electrónico',
          TextFormField(
            initialValue: _form.email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'correo@ejemplo.com'),
            onChanged: (v) => _form = _form.copyWith(email: v),
          ),
        );

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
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
              if (isMobile) ...[
                firstNameField,
                const SizedBox(height: 16),
                lastNameField,
                const SizedBox(height: 16),
                idField,
                const SizedBox(height: 16),
                emailField,
              ] else ...[
                Row(
                  children: [
                    Expanded(child: firstNameField),
                    const SizedBox(width: 16),
                    Expanded(child: lastNameField),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: idField),
                    const SizedBox(width: 16),
                    Expanded(child: emailField),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              PhoneListField(
                label: 'Teléfonos de Contacto',
                phones: _form.phone,
                onChanged: (v) => setState(() => _form = _form.copyWith(phone: v)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpecialtyCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 550;

        final regField = _buildField(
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
        );

        final societyField = _buildField(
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
        );

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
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
              if (isMobile) ...[
                regField,
                const SizedBox(height: 16),
                societyField,
              ] else ...[
                Row(
                  children: [
                    Expanded(child: regField),
                    const SizedBox(width: 16),
                    Expanded(child: societyField),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSignatureCard() {
    final hasSig = _form.hasSavedSignature;
    final sigBytes = hasSig ? _safeDecodeBase64(_form.savedSignature) : null;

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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.brandPrimary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.draw_rounded, color: AppTheme.brandPrimary, size: 18),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Firma Médica Manuscrita',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                ),
              ),
              if (hasSig)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 12, color: Color(0xFF15803D)),
                      SizedBox(width: 4),
                      Text(
                        'Activa',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Firma gráfica que se estampará en las recetas emitidas.',
            style: TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary),
          ),
          const SizedBox(height: 16),
          if (hasSig) ...[
            Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Center(
                child: sigBytes != null
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.memory(sigBytes, fit: BoxFit.contain),
                      )
                    : const Text(
                        'Firma registrada (vista previa no disponible)',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _loading ? null : _handleDrawSignature,
                  icon: const Icon(Icons.edit, size: 15),
                  label: const Text('Trazar Nueva', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _handleUploadSignatureImage,
                  icon: const Icon(Icons.upload_file_rounded, size: 15),
                  label: const Text('Subir Imagen', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                TextButton.icon(
                  onPressed: _loading ? null : _handleDeleteSignature,
                  icon: const Icon(Icons.delete_outline, size: 15, color: AppTheme.brandError),
                  label: const Text('Eliminar', style: TextStyle(fontSize: 12, color: AppTheme.brandError)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
              ),
              child: Column(
                children: [
                  Icon(Icons.history_edu_rounded, size: 36, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  const Text(
                    'No tienes una firma guardada.',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.brandText),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Regístrala una vez para estamparla automáticamente en tus recetas médicas.',
                    style: TextStyle(fontSize: 11.5, color: AppTheme.brandTextSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _loading ? null : _handleDrawSignature,
                        icon: const Icon(Icons.draw_rounded, size: 16),
                        label: const Text('Trazar Firma', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.brandPrimary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _handleUploadSignatureImage,
                        icon: const Icon(Icons.upload_file_rounded, size: 16),
                        label: const Text('Subir Imagen', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
          _buildInfoRow('Emisor', 'Sistema CreaMed'),
          _buildInfoRow('Verificación', 'QR Público y Hash Criptográfico'),
          const Divider(height: 24),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PIN Local de Firma Guardada',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                    ),
                    Text(
                      'Solicita confirmación de PIN al emitir recetas con firma guardada.',
                      style: TextStyle(fontSize: 11.5, color: AppTheme.brandTextSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (_hasPin)
                TextButton(
                  onPressed: _removeSignaturePin,
                  child: const Text('Quitar PIN', style: TextStyle(color: AppTheme.brandError)),
                ),
              OutlinedButton(
                onPressed: _configureSignaturePin,
                child: Text(_hasPin ? 'Cambiar PIN' : 'Configurar PIN'),
              ),
            ],
          ),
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

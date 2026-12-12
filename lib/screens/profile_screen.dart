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
import '../widgets/api_error_banner.dart';
import '../widgets/signature_pad_dialog.dart';
import 'profile/widgets/profile_header_card.dart';
import 'profile/widgets/profile_info_section.dart';
import 'profile/widgets/profile_security_card.dart';
import 'profile/widgets/profile_signature_section.dart';

class ProfileScreen extends StatefulWidget {
  final ISignaturePinStorage? pinStorage;

  const ProfileScreen({super.key, this.pinStorage});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Profile _form;
  bool _loading = false;
  bool _hasPin = false;
  String _success = '';
  String _error = '';

  ISignaturePinStorage _resolvePinStorage() {
    if (widget.pinStorage != null) {
      return widget.pinStorage!;
    }
    try {
      return Provider.of<ISignaturePinStorage>(context, listen: false);
    } catch (_) {
      return SecureAuthStorage();
    }
  }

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
    final hasPin = await _resolvePinStorage().hasSignaturePin();
    if (mounted) {
      setState(() => _hasPin = hasPin);
    }
  }

  Future<bool> _verifyCurrentPinBeforeMutation() async {
    final storage = _resolvePinStorage();
    final lockout = await storage.getPinLockoutRemaining();
    if (lockout != null && lockout.inSeconds > 0) {
      if (mounted) {
        final mins = (lockout.inSeconds / 60).ceil();
        setState(() {
          _error = 'PIN bloqueado temporalmente tras varios intentos fallidos. Intente en $mins min.';
          _success = '';
        });
      }
      return false;
    }

    if (!mounted) return false;
    final result = await showDialog<_PinVerifyResult>(
      context: context,
      builder: (_) => _VerifyCurrentPinDialog(storage: storage),
    );

    if (result?.lockoutMinutes != null && mounted) {
      setState(() {
        _error = 'PIN bloqueado temporalmente. Intente en ${result!.lockoutMinutes} min.';
        _success = '';
      });
    }
    return result?.verified == true;
  }

  Future<void> _configureSignaturePin() async {
    if (_hasPin) {
      final verified = await _verifyCurrentPinBeforeMutation();
      if (!verified || !mounted) return;
    }

    final entered = await showDialog<String>(
      context: context,
      builder: (_) => const _ConfigurePinDialog(),
    );

    if (entered != null && entered.length >= 4) {
      await _resolvePinStorage().saveSignaturePin(entered);
      if (mounted) {
        setState(() {
          _hasPin = true;
          _error = '';
          _success = 'PIN de seguridad para firma médica guardado en almacenamiento cifrado.';
        });
      }
    }
  }

  Future<void> _removeSignaturePin() async {
    if (_hasPin) {
      final verified = await _verifyCurrentPinBeforeMutation();
      if (!verified || !mounted) return;
    }

    await _resolvePinStorage().clearSignaturePin();
    if (mounted) {
      setState(() {
        _hasPin = false;
        _error = '';
        _success = 'PIN de firma médica eliminado.';
      });
    }
  }

  Future<void> _handleChangePassword() async {
    final payload = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );

    if (payload != null && mounted) {
      setState(() {
        _loading = true;
        _success = '';
        _error = '';
      });
      try {
        await context.read<AuthProvider>().updateProfile({
          ..._form.toJson(),
          ...payload,
        });
        if (mounted) {
          setState(() => _success = 'Contraseña actualizada correctamente.');
        }
      } catch (e) {
        if (mounted) {
          setState(() => _error = e.toString());
        }
      } finally {
        if (mounted) {
          setState(() => _loading = false);
        }
      }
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
        pinStorage: widget.pinStorage,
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
      if (mounted) {
        setState(() => _error = 'Error al cargar imagen de firma: $e');
      }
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
    final palette = context.palette;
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
              backgroundColor: palette.error,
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
            _form = auth.user ?? _form.copyWith(clearSavedSignature: true);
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
    final palette = context.palette;
    final authUser = context.watch<AuthProvider>().user;

    final initials = '${_form.firstName.isNotEmpty ? _form.firstName[0].toUpperCase() : ''}${_form.lastName.isNotEmpty ? _form.lastName[0].toUpperCase() : ''}';
    final fullName = '${_form.firstName} ${_form.lastName}'.trim();
    final specialtyName = _form.specialty?.name.isNotEmpty == true
        ? _form.specialty!.name
        : 'Médico General / Especialista';

    final sigBytes = _form.hasSavedSignature ? _safeDecodeBase64(_form.savedSignature) : null;

    final infoSection = ProfileInfoSection(
      form: _form,
      onFormChanged: (updated) => setState(() => _form = updated),
    );

    final signatureSection = ProfileSignatureSection(
      hasSavedSignature: _form.hasSavedSignature,
      signatureBytes: sigBytes,
      loading: _loading,
      onDrawSignature: _handleDrawSignature,
      onUploadSignature: _handleUploadSignatureImage,
      onDeleteSignature: _handleDeleteSignature,
    );

    final securitySection = ProfileSecurityCard(
      hasValidCertificate: authUser?.hasValidCertificate ?? false,
      certificateExpiresAt: authUser?.certificateExpiresAt,
      hasPin: _hasPin,
      loading: _loading,
      onConfigurePin: _configureSignaturePin,
      onRemovePin: _removeSignaturePin,
      onChangePassword: _handleChangePassword,
    );

    final saveCard = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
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
              backgroundColor: palette.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileHeaderCard(
          initials: initials,
          fullName: fullName,
          specialtyName: specialtyName,
          email: _form.email,
          identification: _form.identification,
          isMedicVerified: authUser?.isMedicVerified ?? false,
        ),
        const SizedBox(height: 24),

        if (_success.isNotEmpty) _buildAlert(_success, palette.success, Icons.check_circle_outline),
        if (_error.isNotEmpty) ApiErrorBanner(error: _error, onDismiss: () => setState(() => _error = '')),

        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 900;
            return isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: infoSection),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            signatureSection,
                            const SizedBox(height: 24),
                            securitySection,
                            const SizedBox(height: 24),
                            saveCard,
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      infoSection,
                      const SizedBox(height: 24),
                      signatureSection,
                      const SizedBox(height: 24),
                      securitySection,
                      const SizedBox(height: 24),
                      saveCard,
                    ],
                  );
          },
        ),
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

class _PinVerifyResult {
  final bool verified;
  final int? lockoutMinutes;

  const _PinVerifyResult({this.verified = false, this.lockoutMinutes});
}

class _VerifyCurrentPinDialog extends StatefulWidget {
  final ISignaturePinStorage storage;

  const _VerifyCurrentPinDialog({required this.storage});

  @override
  State<_VerifyCurrentPinDialog> createState() => _VerifyCurrentPinDialogState();
}

class _VerifyCurrentPinDialogState extends State<_VerifyCurrentPinDialog> {
  final _controller = TextEditingController();
  String? _dialogError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Verificar PIN Actual'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ingrese su PIN actual para autorizar el cambio en su configuración de firma.',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: 'PIN actual',
              errorText: _dialogError,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, const _PinVerifyResult()),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            final entered = _controller.text.trim();
            if (entered.isEmpty) {
              setState(() => _dialogError = 'Ingrese su PIN actual');
              return;
            }
            final ok = await widget.storage.verifySignaturePin(entered);
            if (!context.mounted) return;
            if (ok) {
              Navigator.pop(context, const _PinVerifyResult(verified: true));
            } else {
              final remaining = await widget.storage.getPinLockoutRemaining();
              if (!context.mounted) return;
              if (remaining != null && remaining.inSeconds > 0) {
                final mins = (remaining.inSeconds / 60).ceil();
                Navigator.pop(context, _PinVerifyResult(lockoutMinutes: mins));
              } else {
                setState(() => _dialogError = 'PIN actual incorrecto');
              }
            }
          },
          child: const Text('Verificar'),
        ),
      ],
    );
  }
}

class _ConfigurePinDialog extends StatefulWidget {
  const _ConfigurePinDialog();

  @override
  State<_ConfigurePinDialog> createState() => _ConfigurePinDialogState();
}

class _ConfigurePinDialogState extends State<_ConfigurePinDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Configurar PIN de Firma Médica'),
      content: TextField(
        controller: _controller,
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
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.length >= 4 && int.tryParse(text) != null) {
              Navigator.pop(context, text);
            }
          },
          child: const Text('Guardar PIN'),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _dialogError;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cambiar Contraseña'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña actual'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _newCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Nueva contraseña (mín. 8 caracteres)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirmar nueva contraseña'),
            ),
            if (_dialogError != null) ...[
              const SizedBox(height: 10),
              Text(
                _dialogError!,
                style: TextStyle(color: context.palette.error, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_currentCtrl.text.isEmpty) {
              setState(() => _dialogError = 'Ingrese su contraseña actual');
              return;
            }
            if (_newCtrl.text.length < 8) {
              setState(() => _dialogError = 'La nueva contraseña debe tener al menos 8 caracteres');
              return;
            }
            if (_newCtrl.text != _confirmCtrl.text) {
              setState(() => _dialogError = 'Las contraseñas no coinciden');
              return;
            }
            Navigator.pop(context, {
              'current_password': _currentCtrl.text,
              'password': _newCtrl.text,
              'password_confirmation': _confirmCtrl.text,
            });
          },
          child: const Text('Actualizar'),
        ),
      ],
    );
  }
}

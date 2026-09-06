import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/api_error_banner.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _error = '';
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _error = '';
      _loading = true;
    });

    try {
      await context.read<AuthProvider>().login(
            _emailController.text.trim(),
            _passwordController.text,
          );
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildLogo() {
    return const Center(
      child: Text(
        'CreaMed',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: AppTheme.brandPrimary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.brandBackground,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.brandSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.brandBorder),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildLogo(),
                        const SizedBox(height: 20),
                        const Text(
                          'Iniciar sesión',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.brandPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        if (_error.isNotEmpty)
                          ApiErrorBanner(
                            error: _error,
                            onDismiss: () => setState(() => _error = ''),
                          ),
                        const Text(
                          'Correo electrónico',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          key: const ValueKey('email_field'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                          decoration: const InputDecoration(hintText: 'doctor@example.com'),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Contraseña',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
                        ),
                        const SizedBox(height: 4),
                        TextFormField(
                          key: const ValueKey('password_field'),
                          controller: _passwordController,
                          obscureText: true,
                          validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                          decoration: const InputDecoration(),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 42,
                          child: ElevatedButton(
                            key: const ValueKey('login_button'),
                            onPressed: _loading ? null : _handleLogin,
                            child: Text(_loading ? 'Ingresando...' : 'Iniciar sesión'),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: AppTheme.brandBorder),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              '¿Eres un médico nuevo?',
                              style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
                            ),
                            TextButton(
                              onPressed: () => context.go('/register'),
                              child: const Text(
                                'Regístrate aquí',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.brandAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

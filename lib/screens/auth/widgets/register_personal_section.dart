import 'package:flutter/material.dart';
import '../../../widgets/phone_list_field.dart';
import 'register_section_card.dart';

class RegisterPersonalSection extends StatelessWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController identificationController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController passwordConfirmController;
  final bool obscurePassword;
  final bool obscureConfirm;
  final List<String> phones;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirm;
  final ValueChanged<List<String>> onPhonesChanged;

  const RegisterPersonalSection({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.identificationController,
    required this.emailController,
    required this.passwordController,
    required this.passwordConfirmController,
    required this.obscurePassword,
    required this.obscureConfirm,
    required this.phones,
    required this.onTogglePassword,
    required this.onToggleConfirm,
    required this.onPhonesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 550;

        final firstNameField = RegisterLabeledField(
          label: 'Nombres *',
          child: TextFormField(
            controller: firstNameController,
            textCapitalization: TextCapitalization.words,
            validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa tus nombres' : null,
            decoration: const InputDecoration(hintText: 'Ej. Gregory'),
          ),
        );

        final lastNameField = RegisterLabeledField(
          label: 'Apellidos *',
          child: TextFormField(
            controller: lastNameController,
            textCapitalization: TextCapitalization.words,
            validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa tus apellidos' : null,
            decoration: const InputDecoration(hintText: 'Ej. House'),
          ),
        );

        final identificationField = RegisterLabeledField(
          label: 'Cédula / Identificación *',
          child: TextFormField(
            controller: identificationController,
            validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa tu documento de identidad' : null,
            decoration: const InputDecoration(hintText: 'Ej. V-12345678'),
          ),
        );

        final emailField = RegisterLabeledField(
          label: 'Correo Electrónico *',
          child: TextFormField(
            controller: emailController,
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

        final passwordField = RegisterLabeledField(
          label: 'Contraseña *',
          child: TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Ingresa una contraseña';
              if (v.length < 8) return 'Mínimo 8 caracteres';
              return null;
            },
            decoration: InputDecoration(
              hintText: 'Mínimo 8 caracteres',
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
                onPressed: onTogglePassword,
              ),
            ),
          ),
        );

        final confirmPasswordField = RegisterLabeledField(
          label: 'Confirmar Contraseña *',
          child: TextFormField(
            controller: passwordConfirmController,
            obscureText: obscureConfirm,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Confirma tu contraseña';
              if (v != passwordController.text) {
                return 'Las contraseñas no coinciden';
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: 'Repite la contraseña',
              suffixIcon: IconButton(
                icon: Icon(
                  obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
                onPressed: onToggleConfirm,
              ),
            ),
          ),
        );

        return RegisterSectionCard(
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
              phones: phones,
              onChanged: onPhonesChanged,
            ),
          ],
        );
      },
    );
  }
}

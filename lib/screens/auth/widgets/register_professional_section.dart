import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import 'register_section_card.dart';

class RegisterProfessionalSection extends StatelessWidget {
  final TextEditingController specialtyNameController;
  final TextEditingController medicRegistrationController;
  final TextEditingController medicSocietyController;

  const RegisterProfessionalSection({
    super.key,
    required this.specialtyNameController,
    required this.medicRegistrationController,
    required this.medicSocietyController,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 550;
        final mppsField = RegisterLabeledField(
          label: 'Registro MPPS / Matrícula (7 dígitos) *',
          child: TextFormField(
            controller: medicRegistrationController,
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

        final societyField = RegisterLabeledField(
          label: 'Colegio de Médicos / Sociedad *',
          child: TextFormField(
            controller: medicSocietyController,
            validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa tu colegiatura o sociedad' : null,
            decoration: const InputDecoration(
              hintText: 'Ej. 136550 / CMD-2024',
            ),
          ),
        );

        return RegisterSectionCard(
          icon: Icons.medical_services_outlined,
          title: '2. Especialidad y Credenciales Médicas',
          subtitle: 'Aparecerán impresas en el encabezado oficial de todas tus recetas y récipes',
          children: [
            RegisterLabeledField(
              label: 'Nombre de la Especialidad *',
              child: TextFormField(
                controller: specialtyNameController,
                validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa tu especialidad médica' : null,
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
    );
  }
}

class RegisterRoomSection extends StatelessWidget {
  final bool includeRoom;
  final TextEditingController roomNameController;
  final TextEditingController roomAddressController;
  final TextEditingController roomPhoneController;
  final ValueChanged<bool> onIncludeRoomChanged;

  const RegisterRoomSection({
    super.key,
    required this.includeRoom,
    required this.roomNameController,
    required this.roomAddressController,
    required this.roomPhoneController,
    required this.onIncludeRoomChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return RegisterSectionCard(
      icon: Icons.local_hospital_outlined,
      title: '4. Consultorio o Centro de Atención (Opcional)',
      subtitle: 'Configura tu primer consultorio para asociarlo a tus recetas médicas de inmediato',
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Deseo registrar mi primer consultorio ahora',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: palette.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Puedes agregar más consultorios más adelante en cualquier momento.',
                    style: TextStyle(fontSize: 12, color: palette.textSecondary),
                  ),
                ],
              ),
            ),
            Switch(
              value: includeRoom,
              onChanged: onIncludeRoomChanged,
            ),
          ],
        ),
        if (includeRoom) ...[
          const Divider(height: 24),
          RegisterLabeledField(
            label: 'Nombre de la Clínica o Consultorio *',
            child: TextFormField(
              controller: roomNameController,
              validator: (v) {
                if (includeRoom && (v == null || v.trim().isEmpty)) {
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
              final addressField = RegisterLabeledField(
                label: 'Dirección del Consultorio',
                child: TextFormField(
                  controller: roomAddressController,
                  decoration: const InputDecoration(
                    hintText: 'Ej. Av. Principal con Calle 4, Piso 2, Cons. 204',
                  ),
                ),
              );

              final phoneField = RegisterLabeledField(
                label: 'Teléfono de Contacto',
                child: TextFormField(
                  controller: roomPhoneController,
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
    );
  }
}

import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/profile.dart';
import '../../../models/specialty.dart';
import '../../../widgets/phone_list_field.dart';

class ProfileInfoSection extends StatelessWidget {
  final Profile form;
  final ValueChanged<Profile> onFormChanged;

  const ProfileInfoSection({
    super.key,
    required this.form,
    required this.onFormChanged,
  });

  Widget _buildField(BuildContext context, String label, Widget child) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: palette.primary),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 550;

            final firstNameField = _buildField(
              context,
              'Nombre',
              TextFormField(
                initialValue: form.firstName,
                decoration: const InputDecoration(hintText: 'Ej. Pauline'),
                onChanged: (v) => onFormChanged(form.copyWith(firstName: v)),
              ),
            );

            final lastNameField = _buildField(
              context,
              'Apellido',
              TextFormField(
                initialValue: form.lastName,
                decoration: const InputDecoration(hintText: 'Ej. Bergstrom'),
                onChanged: (v) => onFormChanged(form.copyWith(lastName: v)),
              ),
            );

            final idField = _buildField(
              context,
              'Cédula / Identificación',
              TextFormField(
                initialValue: form.identification,
                decoration: const InputDecoration(hintText: 'Ej. V-12345678'),
                onChanged: (v) => onFormChanged(form.copyWith(identification: v)),
              ),
            );

            final emailField = _buildField(
              context,
              'Correo Electrónico',
              TextFormField(
                initialValue: form.email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'correo@ejemplo.com'),
                onChanged: (v) => onFormChanged(form.copyWith(email: v)),
              ),
            );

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
                  Row(
                    children: [
                      Icon(Icons.person_outline, color: palette.accent, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Datos Personales y de Contacto',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.primary),
                        ),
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
                    phones: form.phone,
                    onChanged: (v) => onFormChanged(form.copyWith(phone: v)),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 550;

            final regField = _buildField(
              context,
              'Registro MPPS / Matrícula',
              TextFormField(
                initialValue: form.specialty?.identification.medicRegistration ?? '',
                decoration: const InputDecoration(hintText: 'Ej. 758056'),
                onChanged: (v) {
                  onFormChanged(
                    form.copyWith(
                      specialty: Specialty(
                        id: form.specialty?.id,
                        name: form.specialty?.name ?? '',
                        identification: SpecialtyIdentification(
                          medicSociety: form.specialty?.identification.medicSociety ?? '',
                          medicRegistration: v,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );

            final societyField = _buildField(
              context,
              'Colegio de Médicos / Sociedad',
              TextFormField(
                initialValue: form.specialty?.identification.medicSociety ?? '',
                decoration: const InputDecoration(hintText: 'Ej. 136550'),
                onChanged: (v) {
                  onFormChanged(
                    form.copyWith(
                      specialty: Specialty(
                        id: form.specialty?.id,
                        name: form.specialty?.name ?? '',
                        identification: SpecialtyIdentification(
                          medicSociety: v,
                          medicRegistration: form.specialty?.identification.medicRegistration ?? '',
                        ),
                      ),
                    ),
                  );
                },
              ),
            );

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
                  Row(
                    children: [
                      Icon(Icons.medical_services_outlined, color: palette.accent, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Especialidad Médica y Colegiatura',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildField(
                    context,
                    'Nombre de la Especialidad',
                    TextFormField(
                      initialValue: form.specialty?.name ?? '',
                      decoration: const InputDecoration(hintText: 'Ej. Pediatría, Medicina Interna, Cardiología'),
                      onChanged: (v) {
                        onFormChanged(
                          form.copyWith(
                            specialty: Specialty(
                              id: form.specialty?.id,
                              name: v,
                              identification: form.specialty?.identification ?? SpecialtyIdentification(),
                            ),
                          ),
                        );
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
        ),
      ],
    );
  }
}

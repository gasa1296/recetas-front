import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:front/providers/auth_provider.dart';
import 'package:front/screens/register_screen.dart';

void main() {
  Widget createRegisterScreen() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MaterialApp(
        home: RegisterScreen(),
      ),
    );
  }

  group('RegisterScreen Widget Tests', () {
    testWidgets('renders all doctor registration sections and fields', (WidgetTester tester) async {
      await tester.pumpWidget(createRegisterScreen());
      await tester.pumpAndSettle();

      // Header and title
      expect(find.text('Alta Profesional de Médicos'), findsOneWidget);
      expect(find.text('1. Datos Personales y de Acceso'), findsOneWidget);
      expect(find.text('2. Especialidad y Credenciales Médicas'), findsOneWidget);
      expect(find.text('3. Firma Médica Manuscrita (Opcional)'), findsOneWidget);
      expect(find.text('4. Consultorio o Centro de Atención (Opcional)'), findsOneWidget);

      // Key field labels
      expect(find.text('Nombres *'), findsOneWidget);
      expect(find.text('Apellidos *'), findsOneWidget);
      expect(find.text('Cédula / Identificación *'), findsOneWidget);
      expect(find.text('Correo Electrónico *'), findsOneWidget);
      expect(find.text('Contraseña *'), findsOneWidget);
      expect(find.text('Confirmar Contraseña *'), findsOneWidget);
      expect(find.text('Nombre de la Especialidad *'), findsOneWidget);
      expect(find.text('Registro MPPS / Matrícula (7 dígitos) *'), findsOneWidget);
      expect(find.text('Colegio de Médicos / Sociedad *'), findsOneWidget);

      // Submit button
      expect(find.text('Completar Registro y Entrar al Sistema'), findsOneWidget);
    });

    testWidgets('triggers form validation on empty submit', (WidgetTester tester) async {
      await tester.pumpWidget(createRegisterScreen());
      await tester.pumpAndSettle();

      // Tap submit button without filling fields
      final submitButton = find.text('Completar Registro y Entrar al Sistema');
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Validation errors should appear
      expect(find.text('Ingresa tus nombres'), findsOneWidget);
      expect(find.text('Ingresa tus apellidos'), findsOneWidget);
      expect(find.text('Ingresa tu documento de identidad'), findsOneWidget);
      expect(find.text('Ingresa tu correo'), findsOneWidget);
      expect(find.text('Ingresa una contraseña'), findsOneWidget);
      expect(find.text('Ingresa tu especialidad médica'), findsOneWidget);
      expect(find.text('Ingresa tu registro MPPS'), findsOneWidget);
      expect(find.text('Ingresa tu colegiatura o sociedad'), findsOneWidget);
    });

    testWidgets('toggles consultorio fields when switch is enabled', (WidgetTester tester) async {
      await tester.pumpWidget(createRegisterScreen());
      await tester.pumpAndSettle();

      final switchWidget = find.byType(Switch);
      await tester.ensureVisible(switchWidget);
      expect(find.text('Nombre de la Clínica o Consultorio *'), findsNothing);

      // Turn on switch
      await tester.tap(switchWidget);
      await tester.pumpAndSettle();

      expect(find.text('Nombre de la Clínica o Consultorio *'), findsOneWidget);
      expect(find.text('Dirección del Consultorio'), findsOneWidget);
    });
  });
}

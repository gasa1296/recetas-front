import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:front/screens/rooms/rooms_form_screen.dart';
import 'package:front/widgets/appointment_form_dialog.dart';
import 'package:front/widgets/examination_form_dialog.dart';
import 'package:front/models/appointment.dart';
import 'package:front/models/patient.dart';
import 'package:front/models/room.dart';
import 'package:front/services/api_service.dart';
import 'package:front/providers/rooms_provider.dart';

class MockFailingRoomsProvider extends RoomsProvider {
  final Map<String, List<String>> errorsToThrow;

  MockFailingRoomsProvider(this.errorsToThrow);

  @override
  Future<void> saveRoom(int? id, dynamic room) async {
    throw ApiException(
      'Los datos proporcionados no son válidos.',
      statusCode: 422,
      errors: errorsToThrow,
    );
  }
}

void main() {
  Widget wrapWithScaffold(Widget child, {RoomsProvider? roomsProvider}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<RoomsProvider>(
          create: (_) => roomsProvider ?? RoomsProvider(),
        ),
      ],
      child: MaterialApp(
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RoomsFormScreen displays field validation errors from ApiException and clears on change', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mockProvider = MockFailingRoomsProvider({
      'name': ['El nombre del consultorio ya está registrado.'],
      'identification': ['El código de consultorio es inválido.'],
    });

    await tester.pumpWidget(wrapWithScaffold(const RoomsFormScreen(), roomsProvider: mockProvider));
    await tester.pumpAndSettle();

    // Fill valid text in name and code so client-side validation passes
    final nameFinder = find.widgetWithText(TextFormField, 'Ej. Consultorio 104 - Torre Médica A');
    final codeFinder = find.widgetWithText(TextFormField, 'Ej. SALA-01 o CONS-104');
    await tester.enterText(nameFinder, 'Consultorio 101');
    await tester.enterText(codeFinder, 'CONS-101');
    await tester.pumpAndSettle();

    // Tap submit button
    final saveButton = find.text('Crear Consultorio');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Verify backend field errors are displayed directly in the input fields
    expect(find.text('El nombre del consultorio ya está registrado.'), findsOneWidget);
    expect(find.text('El código de consultorio es inválido.'), findsOneWidget);

    // Edit the name field -> should clear the field error
    await tester.enterText(nameFinder, 'Consultorio 102');
    await tester.pumpAndSettle();

    expect(find.text('El nombre del consultorio ya está registrado.'), findsNothing);
    // Identification error should still be present
    expect(find.text('El código de consultorio es inválido.'), findsOneWidget);
  });

  testWidgets('AppointmentFormDialog displays backend field errors and stays open', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppointmentFormDialog(
            initialPatients: [
              Patient(id: 1, firstName: 'Juan', lastName: 'Pérez', identification: '12345'),
            ],
            initialRooms: [
              Room(id: 2, name: 'Consultorio 1', identification: 'C-01'),
            ],
            appointment: Appointment(
              patientId: 1,
              roomId: 2,
              startsAt: DateTime(2026, 9, 10, 10, 0),
              endsAt: DateTime(2026, 9, 10, 10, 30),
              reason: 'Consulta general',
            ),
            onSave: (app) async {
              throw ApiException(
                'Error de validación en cita',
                statusCode: 422,
                errors: {
                  'reason': ['El motivo de la cita contiene caracteres prohibidos.'],
                },
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Click Guardar Cita
    final saveButton = find.text('Guardar Cita');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Verify error is shown in the reason field
    expect(find.text('El motivo de la cita contiene caracteres prohibidos.'), findsOneWidget);

    // Edit the reason field -> should clear the error
    final reasonFinder = find.widgetWithText(TextFormField, 'Motivo de consulta');
    await tester.enterText(reasonFinder, 'Consulta de rutina corregida');
    await tester.pumpAndSettle();

    expect(find.text('El motivo de la cita contiene caracteres prohibidos.'), findsNothing);
  });

  testWidgets('ExaminationFormDialog displays backend field errors and clears on edit', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExaminationFormDialog(
            onSave: (formData) async {
              throw ApiException(
                'Error de validación en examen',
                statusCode: 422,
                errors: {
                  'name': ['El nombre del examen clínico ya está registrado para este paciente.'],
                  'laboratory_name': ['El laboratorio especificado no está autorizado.'],
                },
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Enter required name
    final nameFinder = find.widgetWithText(TextFormField, 'Nombre del Estudio o Examen *');
    await tester.enterText(nameFinder, 'Hemograma Completo');
    await tester.pumpAndSettle();

    // Submit form
    final submitButton = find.text('Registrar Examen');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Verify field errors are displayed
    expect(find.text('El nombre del examen clínico ya está registrado para este paciente.'), findsOneWidget);
    expect(find.text('El laboratorio especificado no está autorizado.'), findsOneWidget);

    // Edit name -> error should clear
    await tester.enterText(nameFinder, 'Hemograma y Plaquetas');
    await tester.pumpAndSettle();
    expect(find.text('El nombre del examen clínico ya está registrado para este paciente.'), findsNothing);
    expect(find.text('El laboratorio especificado no está autorizado.'), findsOneWidget);
  });
}

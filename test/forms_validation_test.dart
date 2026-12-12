import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:front/screens/login_screen.dart';
import 'package:front/screens/register_screen.dart';
import 'package:front/screens/rooms/rooms_form_screen.dart';
import 'package:front/screens/prescriptions/templates_form_screen.dart';
import 'package:front/screens/prescriptions/prescriptions_form_screen.dart';
import 'package:front/widgets/examination_form_dialog.dart';
import 'package:front/widgets/patient_media_upload_dialog.dart';
import 'package:front/widgets/signature_pad_dialog.dart';
import 'package:front/providers/auth_provider.dart';
import 'package:front/providers/rooms_provider.dart';
import 'package:front/providers/prescriptions_provider.dart';
import 'package:front/providers/templates_provider.dart';
import 'package:front/providers/appointments_provider.dart';
import 'package:front/providers/patient_media_provider.dart';
import 'package:front/providers/examinations_provider.dart';
import 'package:front/services/appointment_service.dart';
import 'package:front/services/auth_storage.dart';
import 'package:front/services/examination_service.dart';
import 'package:front/services/general_service.dart';
import 'package:front/services/patient_media_service.dart';
import 'package:front/services/patient_service.dart';
import 'package:front/services/prescription_service.dart';
import 'package:front/services/prescription_template_service.dart';
import 'package:front/services/room_service.dart';
import 'helpers/fake_api_service.dart';

void main() {
  late FakeApiService fakeApi;

  setUp(() {
    fakeApi = FakeApiService();
  });

  Widget wrapWidget(Widget child, {FakeApiService? apiOverride}) {
    final api = apiOverride ?? fakeApi;
    final storage = InMemoryAuthStorage();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(api: api, storage: storage)),
        ChangeNotifierProvider(create: (_) => RoomsProvider(roomService: RoomService(api: api))),
        ChangeNotifierProvider(create: (_) => PrescriptionsProvider(prescriptionService: PrescriptionService(api: api))),
        ChangeNotifierProvider(create: (_) => TemplatesProvider(templateService: PrescriptionTemplateService(api: api))),
        ChangeNotifierProvider(create: (_) => AppointmentsProvider(appointmentService: AppointmentService(api: api))),
        ChangeNotifierProvider(create: (_) => PatientMediaProvider(patientMediaService: PatientMediaService(api: api))),
        ChangeNotifierProvider(create: (_) => ExaminationsProvider(examinationService: ExaminationService(api: api))),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  Widget wrapDialog(Widget dialog, {FakeApiService? apiOverride}) {
    final api = apiOverride ?? fakeApi;
    final storage = InMemoryAuthStorage();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(api: api, storage: storage)),
        ChangeNotifierProvider(create: (_) => RoomsProvider(roomService: RoomService(api: api))),
        ChangeNotifierProvider(create: (_) => PrescriptionsProvider(prescriptionService: PrescriptionService(api: api))),
        ChangeNotifierProvider(create: (_) => TemplatesProvider(templateService: PrescriptionTemplateService(api: api))),
        ChangeNotifierProvider(create: (_) => AppointmentsProvider(appointmentService: AppointmentService(api: api))),
        ChangeNotifierProvider(create: (_) => PatientMediaProvider(patientMediaService: PatientMediaService(api: api))),
        ChangeNotifierProvider(create: (_) => ExaminationsProvider(examinationService: ExaminationService(api: api))),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Center(child: dialog),
        ),
      ),
    );
  }

  group('Forms Validation Matrix: Incomplete Data (Multiple Cases)', () {
    testWidgets('Case 1A: LoginForm empty submission', (tester) async {
      await tester.pumpWidget(wrapWidget(const LoginScreen()));
      await tester.pumpAndSettle();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Iniciar sesión');
      expect(submitBtn, findsOneWidget);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Requerido'), findsNWidgets(2));
    });

    testWidgets('Case 1B: RegisterForm empty submission', (tester) async {
      await tester.pumpWidget(wrapWidget(const RegisterScreen()));
      await tester.pumpAndSettle();

      final submitBtn = find.text('Completar Registro y Entrar al Sistema');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Ingresa tus nombres'), findsOneWidget);
      expect(find.text('Ingresa tus apellidos'), findsOneWidget);
      expect(find.text('Ingresa tu documento de identidad'), findsOneWidget);
      expect(find.text('Ingresa tu correo'), findsOneWidget);
      expect(find.text('Ingresa una contraseña'), findsOneWidget);
    });

    testWidgets('Case 1C: RoomsForm empty submission', (tester) async {
      await tester.pumpWidget(wrapWidget(const Scaffold(body: RoomsFormScreen())));
      await tester.pumpAndSettle();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Crear Consultorio');
      expect(submitBtn, findsOneWidget);
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('El nombre es obligatorio'), findsOneWidget);
      expect(find.text('La identificación es obligatoria'), findsOneWidget);
    });

    testWidgets('Case 1D: TemplatesForm with name but empty medicaments', (tester) async {
      await tester.pumpWidget(wrapWidget(const Scaffold(body: TemplatesFormScreen())));
      await tester.pumpAndSettle();

      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, 'Tratamiento Hipertensión');

      final submitBtn = find.widgetWithText(ElevatedButton, 'Guardar Plantilla');
      expect(submitBtn, findsOneWidget);
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Debes agregar al menos un medicamento a la plantilla.'), findsOneWidget);
    });

    testWidgets('Case 1E: PrescriptionsForm empty submission triggers all required patient validations', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: PrescriptionsFormScreen(
              patientService: PatientService(api: fakeApi),
              prescriptionService: PrescriptionService(api: fakeApi),
              roomService: RoomService(api: fakeApi),
              generalService: GeneralService(api: fakeApi),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Guardar receta');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Requerido'), findsAtLeastNWidgets(2));
      expect(find.text('La fecha de nacimiento es obligatoria'), findsOneWidget);
    });

    testWidgets('Case 1F: PrescriptionsForm with names filled but empty birth date', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: PrescriptionsFormScreen(
              patientService: PatientService(api: fakeApi),
              prescriptionService: PrescriptionService(api: fakeApi),
              roomService: RoomService(api: fakeApi),
              generalService: GeneralService(api: fakeApi),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final idField = find.widgetWithText(TextFormField, 'Escriba la identificación para buscar o crear...');
      await tester.enterText(idField, 'V-11223344');

      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(1), 'Laura');
      await tester.enterText(textFields.at(2), 'Gómez');

      final submitBtn = find.widgetWithText(ElevatedButton, 'Guardar receta');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('La fecha de nacimiento es obligatoria'), findsOneWidget);
    });

    testWidgets('Case 1G: ExaminationFormDialog with missing examination name', (tester) async {
      await tester.pumpWidget(wrapDialog(const ExaminationFormDialog()));
      await tester.pumpAndSettle();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Registrar Examen');
      expect(submitBtn, findsOneWidget);
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Ingrese el nombre del examen'), findsOneWidget);
    });

    testWidgets('Case 1H: PatientMediaUploadDialog with missing file', (tester) async {
      await tester.pumpWidget(wrapDialog(const PatientMediaUploadDialog(patientId: 1)));
      await tester.pumpAndSettle();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Subir Archivo');
      expect(submitBtn, findsOneWidget);
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Debe seleccionar un archivo para subir.'), findsOneWidget);
    });

    testWidgets('Case 1I: SignaturePadDialog disabled submit on empty signature', (tester) async {
      await tester.pumpWidget(wrapDialog(const SignaturePadDialog()));
      await tester.pumpAndSettle();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Firmar y Emitir');
      expect(submitBtn, findsOneWidget);
      final buttonWidget = tester.widget<ElevatedButton>(submitBtn);
      expect(buttonWidget.onPressed, isNull);
    });
  });

  group('Forms Validation Matrix: Erroneous / Invalid Data (Multiple Cases)', () {
    testWidgets('Case 2A: RegisterForm password mismatch rejection', (tester) async {
      await tester.pumpWidget(wrapWidget(const RegisterScreen()));
      await tester.pumpAndSettle();

      final submitBtn = find.text('Completar Registro y Entrar al Sistema');
      final passField = find.byType(TextFormField).at(4);
      final confirmPassField = find.byType(TextFormField).at(5);

      await tester.enterText(passField, 'password123');
      await tester.enterText(confirmPassField, 'mismatch_pass');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Las contraseñas no coinciden'), findsOneWidget);
    });

    testWidgets('Case 2B: PrescriptionsForm future birth date rejection', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: PrescriptionsFormScreen(
              patientService: PatientService(api: fakeApi),
              prescriptionService: PrescriptionService(api: fakeApi),
              roomService: RoomService(api: fakeApi),
              generalService: GeneralService(api: fakeApi),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final birthDateField = find.widgetWithText(TextFormField, 'AAAA-MM-DD');
      await tester.enterText(birthDateField, '2045-12-31');

      final submitBtn = find.widgetWithText(ElevatedButton, 'Guardar receta');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('La fecha no puede ser futura'), findsOneWidget);
    });

    testWidgets('Case 2C: PrescriptionsForm malformed birth date format rejection', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: PrescriptionsFormScreen(
              patientService: PatientService(api: fakeApi),
              prescriptionService: PrescriptionService(api: fakeApi),
              roomService: RoomService(api: fakeApi),
              generalService: GeneralService(api: fakeApi),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final birthDateField = find.widgetWithText(TextFormField, 'AAAA-MM-DD');
      await tester.enterText(birthDateField, 'fecha-invalida');

      final submitBtn = find.widgetWithText(ElevatedButton, 'Guardar receta');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Formato inválido (AAAA-MM-DD)'), findsOneWidget);
    });

    testWidgets('Case 2D: PrescriptionsForm malformed email rejection', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: PrescriptionsFormScreen(
              patientService: PatientService(api: fakeApi),
              prescriptionService: PrescriptionService(api: fakeApi),
              roomService: RoomService(api: fakeApi),
              generalService: GeneralService(api: fakeApi),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final emailField = find.byType(TextFormField).at(3);
      await tester.enterText(emailField, 'correo-invalido-sin-arroba');

      final submitBtn = find.widgetWithText(ElevatedButton, 'Guardar receta');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Correo electrónico inválido'), findsOneWidget);
    });
  });

  group('Forms Validation Matrix: Correct Data Form Testing (Multiple Cases)', () {
    testWidgets('Case 3A: PrescriptionsForm with valid birth date clears birthDate error', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: PrescriptionsFormScreen(
              patientService: PatientService(api: fakeApi),
              prescriptionService: PrescriptionService(api: fakeApi),
              roomService: RoomService(api: fakeApi),
              generalService: GeneralService(api: fakeApi),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final idField = find.widgetWithText(TextFormField, 'Escriba la identificación para buscar o crear...');
      await tester.enterText(idField, 'V-20304050');

      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(1), 'Mariana');
      await tester.enterText(textFields.at(2), 'Rodríguez');
      await tester.enterText(textFields.at(3), 'mariana@example.com');

      final birthDateField = find.widgetWithText(TextFormField, 'AAAA-MM-DD');
      await tester.enterText(birthDateField, '1995-08-20');

      final submitBtn = find.widgetWithText(ElevatedButton, 'Guardar receta');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('La fecha de nacimiento es obligatoria'), findsNothing);
      expect(find.text('La fecha no puede ser futura'), findsNothing);
      expect(find.text('Formato inválido (AAAA-MM-DD)'), findsNothing);
      expect(find.text('Correo electrónico inválido'), findsNothing);
    });

    testWidgets('Case 3B: RoomsForm with valid data clears validation errors', (tester) async {
      await tester.pumpWidget(wrapWidget(const Scaffold(body: RoomsFormScreen())));
      await tester.pumpAndSettle();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Crear Consultorio');
      final nameField = find.byType(TextFormField).at(0);
      final idField = find.byType(TextFormField).at(1);

      await tester.enterText(nameField, 'Consultorio Pediatría');
      await tester.enterText(idField, 'ROOM-102');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('El nombre es obligatorio'), findsNothing);
      expect(find.text('La identificación es obligatoria'), findsNothing);
    });

    testWidgets('Case 3C: TemplatesForm with valid name clears name error', (tester) async {
      await tester.pumpWidget(wrapWidget(const Scaffold(body: TemplatesFormScreen())));
      await tester.pumpAndSettle();

      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, 'Protocolo Control Asma');

      final submitBtn = find.widgetWithText(ElevatedButton, 'Guardar Plantilla');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('El nombre de la plantilla es obligatorio'), findsNothing);
    });

    testWidgets('Case 3D: PrescriptionsForm displays vital signs units of measurement and split pressure fields', (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: PrescriptionsFormScreen(
              patientService: PatientService(api: fakeApi),
              prescriptionService: PrescriptionService(api: fakeApi),
              roomService: RoomService(api: fakeApi),
              generalService: GeneralService(api: fakeApi),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Temperatura (°C)'), findsOneWidget);
      expect(find.text('Peso (kg)'), findsOneWidget);
      expect(find.text('Altura (cm)'), findsOneWidget);
      expect(find.text('Presión sistólica (mmHg)'), findsOneWidget);
      expect(find.text('Presión diastólica (mmHg)'), findsOneWidget);
      expect(find.text('Saturación (%)'), findsOneWidget);
      expect(find.text('PPM (ppm)'), findsOneWidget);
    });

    testWidgets('Case 3E: PrescriptionsForm preserves all medicament fields when editing in sequence', (tester) async {
      final customApi = FakeApiService();
      customApi.responses['/prescriptions/10'] = {
        'data': {
          'id': 10,
          'patient_id': 1,
          'room_id': 1,
          'medicaments': [
            {
              'id': 40,
              'active_ingredient': 'ACETAMINOFEN',
              'concentration': '100 mg',
              'type': 'Solucion oral',
              'group': 'Analgesico',
              'dosage': '',
              'frequency': '',
              'duration': '',
              'medicament_quantity': null,
              'recommended_brand': null,
            }
          ],
        }
      };
      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: PrescriptionsFormScreen(
              id: 10,
              patientService: PatientService(api: customApi),
              prescriptionService: PrescriptionService(api: customApi),
              roomService: RoomService(api: customApi),
              generalService: GeneralService(api: customApi),
            ),
          ),
          apiOverride: customApi,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('ACETAMINOFEN'), findsOneWidget);

      Finder fieldForLabel(String label) {
        return find.descendant(
          of: find.ancestor(of: find.text(label), matching: find.byType(SizedBox)).first,
          matching: find.byType(TextFormField),
        );
      }

      await tester.enterText(fieldForLabel('Cantidad *'), '2');
      await tester.enterText(fieldForLabel('Dosificación *'), '12 gotas');
      await tester.enterText(fieldForLabel('Frecuencia *'), 'cada 8 horas');
      await tester.enterText(fieldForLabel('Duración *'), '3 días');
      await tester.enterText(fieldForLabel('Marca'), 'Tempra');

      await tester.pumpAndSettle();

      expect(find.text('2'), findsOneWidget);
      expect(find.text('12 gotas'), findsOneWidget);
      expect(find.text('cada 8 horas'), findsOneWidget);
      expect(find.text('3 días'), findsOneWidget);
      expect(find.text('Tempra'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:front/screens/login_screen.dart';
import 'package:front/screens/register_screen.dart';
import 'package:front/screens/rooms/rooms_form_screen.dart';
import 'package:front/screens/prescriptions/templates_form_screen.dart';
import 'package:front/widgets/appointment_form_dialog.dart';
import 'package:front/widgets/signature_pad_dialog.dart';
import 'package:front/models/appointment.dart';
import 'package:front/models/patient.dart';
import 'package:front/models/room.dart';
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
import 'package:front/services/patient_media_service.dart';
import 'package:front/services/prescription_service.dart';
import 'package:front/services/prescription_template_service.dart';
import 'package:front/services/room_service.dart';
import 'helpers/fake_api_service.dart';

void main() {
  late FakeApiService fakeApi;

  setUp(() {
    fakeApi = FakeApiService();
  });

  Widget wrapWidget(Widget child, {Size size = const Size(800, 600)}) {
    final storage = InMemoryAuthStorage();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(api: fakeApi, storage: storage)),
        ChangeNotifierProvider(create: (_) => RoomsProvider(roomService: RoomService(api: fakeApi))),
        ChangeNotifierProvider(create: (_) => PrescriptionsProvider(prescriptionService: PrescriptionService(api: fakeApi))),
        ChangeNotifierProvider(create: (_) => TemplatesProvider(templateService: PrescriptionTemplateService(api: fakeApi))),
        ChangeNotifierProvider(create: (_) => AppointmentsProvider(appointmentService: AppointmentService(api: fakeApi))),
        ChangeNotifierProvider(create: (_) => PatientMediaProvider(patientMediaService: PatientMediaService(api: fakeApi))),
        ChangeNotifierProvider(create: (_) => ExaminationsProvider(examinationService: ExaminationService(api: fakeApi))),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: child,
        ),
      ),
    );
  }

  group('Responsive Viewport Tests - Zero RenderFlex Overflows', () {
    final viewports = [
      const Size(320, 568), // iPhone SE / Small Phone
      const Size(375, 667), // iPhone 8
      const Size(412, 915), // Pixel 7 / Medium Phone
      const Size(768, 1024), // Tablet
      const Size(1280, 800), // Desktop / Web
    ];

    for (final vp in viewports) {
      testWidgets('LoginScreen renders cleanly without overflow on ${vp.width}x${vp.height}', (tester) async {
        tester.view.physicalSize = vp;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWidget(const LoginScreen(), size: vp));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('RegisterScreen renders cleanly without overflow on ${vp.width}x${vp.height}', (tester) async {
        tester.view.physicalSize = vp;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWidget(const RegisterScreen(), size: vp));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('TemplatesFormScreen renders cleanly without overflow on ${vp.width}x${vp.height}', (tester) async {
        tester.view.physicalSize = vp;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWidget(const Scaffold(body: TemplatesFormScreen()), size: vp));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Forms Validation Matrix: Positive and Edge-Case Validations', () {
    testWidgets('AppointmentFormDialog validates required patient and returns valid appointment', (tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final dummyPatients = [
        Patient(id: 1, firstName: 'Bessie', lastName: 'Jaskolski', identification: '3cdc2a2f'),
      ];
      final dummyRooms = [
        Room(id: 1, name: 'Consultorio A', identification: 'ROOM-1', zip: '12345', address: 'Calle 1'),
      ];

      // State 1: Incomplete submit (no patient selected)
      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showDialog(
                  context: ctx,
                  builder: (_) => AppointmentFormDialog(
                    initialPatients: dummyPatients,
                    initialRooms: dummyRooms,
                  ),
                ),
                child: const Text('Open Dialog 1'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Dialog 1'));
      await tester.pumpAndSettle();

      final submitBtn1 = find.widgetWithText(ElevatedButton, 'Agendar Cita');
      await tester.ensureVisible(submitBtn1);
      await tester.tap(submitBtn1);
      await tester.pumpAndSettle();

      // Error message for required patient dropdown
      expect(find.text('Seleccione un paciente'), findsOneWidget);

      // Cancel dialog 1
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      // State 2: Valid pre-selected patient appointment
      Appointment? result;
      await tester.pumpWidget(
        wrapWidget(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  result = await showDialog<Appointment>(
                    context: ctx,
                    builder: (_) => AppointmentFormDialog(
                      initialPatients: dummyPatients,
                      initialRooms: dummyRooms,
                      initialPatientId: 1,
                    ),
                  );
                },
                child: const Text('Open Dialog 2'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Dialog 2'));
      await tester.pumpAndSettle();

      // Motivo
      final reasonField = find.widgetWithText(TextFormField, 'Motivo de consulta');
      await tester.ensureVisible(reasonField);
      await tester.enterText(reasonField, 'Control de presión arterial');
      await tester.pumpAndSettle();

      // Submit valid appointment
      final submitBtn2 = find.widgetWithText(ElevatedButton, 'Agendar Cita');
      await tester.ensureVisible(submitBtn2);
      await tester.tap(submitBtn2);
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.patientId, equals(1));
      expect(result!.reason, equals('Control de presión arterial'));
    });

    testWidgets('SignaturePadDialog clear and drawing interactions', (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          const Scaffold(
            body: SignaturePadDialog(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final clearBtn = find.widgetWithText(TextButton, 'Limpiar');
      expect(clearBtn, findsOneWidget);
      await tester.tap(clearBtn);
      await tester.pumpAndSettle();

      // Submit button should still be disabled when empty
      final submitBtn = find.widgetWithText(ElevatedButton, 'Firmar y Emitir');
      final btnWidget = tester.widget<ElevatedButton>(submitBtn);
      expect(btnWidget.onPressed, isNull);
    });

    testWidgets('RoomsFormScreen correctly validates fields when submitting', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(wrapWidget(const Scaffold(body: RoomsFormScreen())));
      await tester.pumpAndSettle();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Crear Consultorio');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('El nombre es obligatorio'), findsOneWidget);
      expect(find.text('La identificación es obligatoria'), findsOneWidget);

      // Fill name only
      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), 'Consultorio Metropolitano');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('El nombre es obligatorio'), findsNothing);
      expect(find.text('La identificación es obligatoria'), findsOneWidget);
    });
  });
}

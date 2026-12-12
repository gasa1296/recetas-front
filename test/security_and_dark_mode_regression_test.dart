import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:front/config/theme.dart';
import 'package:front/models/clinical_record.dart';
import 'package:front/models/medicament.dart';
import 'package:front/providers/auth_provider.dart';
import 'package:front/providers/prescriptions_provider.dart';
import 'package:front/providers/statistics_provider.dart';
import 'package:front/providers/theme_provider.dart';
import 'package:front/screens/dashboard_screen.dart';
import 'package:front/screens/login_screen.dart';
import 'package:front/screens/patients/patient_clinical_record_screen.dart';
import 'package:front/screens/prescriptions/prescriptions_form_screen.dart';
import 'package:front/screens/prescriptions/widgets/prescription_dispensations_card.dart';
import 'package:front/screens/profile_screen.dart';
import 'package:front/services/api_service.dart';
import 'package:front/services/auth_storage.dart';
import 'package:front/services/patient_service.dart';
import 'package:front/services/prescription_service.dart';
import 'package:front/services/statistics_service.dart';
import 'package:front/widgets/app_layout.dart';
import 'package:front/widgets/signature_pad_dialog.dart';
import 'helpers/fake_api_service.dart';

void main() {
  group('Security Regression Tests', () {
    testWidgets('SignaturePadDialog enforces PIN in saved mode and 5-attempt lockout', (tester) async {
      final storage = InMemoryAuthStorage();
      await storage.saveSignaturePin('1234');
      const fakeSig = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

      SignatureResult? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  result = await showDialog<SignatureResult>(
                    context: ctx,
                    builder: (_) => SignaturePadDialog(
                      initialSavedSignature: fakeSig,
                      pinStorage: storage,
                    ),
                  );
                },
                child: const Text('Abrir Firma'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir Firma'));
      await tester.pumpAndSettle();

      // Empty PIN rejected in saved mode
      final savedEmitBtn = find.widgetWithText(ElevatedButton, 'Usar Firma Guardada y Emitir');
      await tester.ensureVisible(savedEmitBtn);
      await tester.tap(savedEmitBtn);
      await tester.pumpAndSettle();
      expect(find.text('Ingrese su PIN de seguridad para autorizar la firma.'), findsOneWidget);
      expect(result, isNull);

      // Wrong PIN 5 times triggers lockout
      final pinField = find.byKey(const ValueKey('signature_pin_field'));
      for (int attempt = 1; attempt <= 5; attempt++) {
        await tester.enterText(pinField, '9999');
        await tester.ensureVisible(savedEmitBtn);
        await tester.tap(savedEmitBtn);
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('Firma bloqueada por'), findsOneWidget);

      // Even entering the correct PIN while locked out must fail
      await tester.enterText(pinField, '1234');
      await tester.ensureVisible(savedEmitBtn);
      await tester.tap(savedEmitBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('Demasiados intentos fallidos'), findsOneWidget);
      expect(result, isNull);
    });

    testWidgets('SignaturePadDialog enforces PIN in drawn mode as well', (tester) async {
      final storage = InMemoryAuthStorage();
      await storage.saveSignaturePin('4321');

      SignatureResult? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  result = await showDialog<SignatureResult>(
                    context: ctx,
                    builder: (_) => SignaturePadDialog(pinStorage: storage),
                  );
                },
                child: const Text('Abrir Trazado'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir Trazado'));
      await tester.pumpAndSettle();

      // Draw a stroke on the signature pad GestureDetector so Firmar y Emitir enables
      final canvas = find.byKey(const ValueKey('signature_pad_canvas'));
      final center = tester.getCenter(canvas);
      final gesture = await tester.startGesture(center - const Offset(40, 0));
      for (int i = 1; i <= 10; i++) {
        await gesture.moveBy(const Offset(8, 2));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      final drawEmitBtn = find.widgetWithText(ElevatedButton, 'Firmar y Emitir');
      await tester.ensureVisible(drawEmitBtn);
      await tester.tap(drawEmitBtn);
      await tester.pumpAndSettle();

      // Empty PIN must block drawn signature too
      expect(find.text('Ingrese su PIN de seguridad para autorizar la firma.'), findsOneWidget);
      expect(result, isNull);

      // Correct PIN allows submission
      await tester.enterText(find.byKey(const ValueKey('signature_pin_field')), '4321');
      await tester.ensureVisible(drawEmitBtn);
      await tester.tap(drawEmitBtn);
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      expect(result, isNotNull);
    });

    testWidgets('ProfileScreen requires current PIN verification before changing or removing PIN', (tester) async {
      tester.view.physicalSize = const Size(1000, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = InMemoryAuthStorage();
      await storage.saveSignaturePin('2468');
      await storage.saveToken('tok-test');
      SharedPreferences.setMockInitialValues({});
      final fakeApi = FakeApiService();
      fakeApi.responses['/user'] = {
        'data': {
          'first_name': 'Ana',
          'last_name': 'Pérez',
          'identification': 'V-102030',
          'email': 'ana@creamed.local',
          'phone': [],
          'medic_verified_at': '2026-01-01T00:00:00Z',
          'is_medic_verified': true,
          'has_valid_certificate': true,
        }
      };

      final auth = AuthProvider(api: fakeApi, storage: storage);
      await auth.tryAutoLogin();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<ISignaturePinStorage>.value(value: storage),
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: ProfileScreen(pinStorage: storage),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Click Cambiar PIN -> opens Verificar PIN Actual first
      final changeBtn = find.widgetWithText(OutlinedButton, 'Cambiar PIN');
      await tester.ensureVisible(changeBtn);
      await tester.tap(changeBtn);
      await tester.pumpAndSettle();
      expect(find.text('Verificar PIN Actual'), findsOneWidget);

      // Enter wrong PIN -> stays on verification dialog with error
      await tester.enterText(find.widgetWithText(TextField, 'PIN actual'), '0000');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Verificar'));
      await tester.pumpAndSettle();
      expect(find.text('PIN actual incorrecto'), findsOneWidget);

      // Cancel and test Quitar PIN also demands Verificar PIN Actual
      await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
      await tester.pumpAndSettle();

      final removeBtn = find.widgetWithText(TextButton, 'Quitar PIN');
      await tester.ensureVisible(removeBtn);
      await tester.tap(removeBtn);
      await tester.pumpAndSettle();
      expect(find.text('Verificar PIN Actual'), findsOneWidget);
      expect(await storage.hasSignaturePin(), isTrue);

      // Verify current PIN -> removes PIN
      await tester.enterText(find.widgetWithText(TextField, 'PIN actual'), '2468');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Verificar'));
      await tester.pumpAndSettle();
      expect(await storage.hasSignaturePin(), isFalse);
    });

    test('ApiService 401 on getBytes/getRaw emits onUnauthorized, clears session without wiping PIN, and handles HTML safely', () async {
      final storage = InMemoryAuthStorage();
      await storage.saveToken('expired-jwt');
      await storage.saveSignaturePin('1357');

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/file')) {
          return http.Response('Unauthorized', 401);
        }
        if (request.url.path.endsWith('/raw-401')) {
          return http.Response('Unauthorized', 401);
        }
        return http.Response('<html><body>502 Bad Gateway</body></html>', 502,
            headers: {'content-type': 'text/html'});
      });

      final api = ApiService.withDeps(client: mockClient, storage: storage);
      int unauthorizedEvents = 0;
      final sub = ApiService.onUnauthorized.listen((_) => unauthorizedEvents++);
      addTearDown(sub.cancel);

      // getBytes() on 401
      await expectLater(api.getBytes('/prescriptions/1/file'), throwsA(isA<ApiException>()));
      await Future<void>.delayed(Duration.zero);
      expect(unauthorizedEvents, 1);
      expect(await storage.getToken(), isNull);
      expect(await storage.hasSignaturePin(), isTrue);

      // Restore token and test getRaw() on 401
      await storage.saveToken('expired-jwt-2');
      await expectLater(api.getRaw('/raw-401'), throwsA(isA<ApiException>()));
      await Future<void>.delayed(Duration.zero);
      expect(unauthorizedEvents, 2);
      expect(await storage.getToken(), isNull);
      expect(await storage.hasSignaturePin(), isTrue);

      // HTML error body must throw ApiException, not FormatException
      await expectLater(
        api.get('/bad-gateway'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 502)),
      );
    });

    test('ApiService.sanitizeBodyForLogs redacts current_password, pin and signature_pin', () {
      final api = FakeApiService();
      final rawSanitized = api.sanitizeBodyForLogs({
        'email': 'doc@creamed.local',
        'password': 'secret',
        'current_password': 'old-secret',
        'pin': '1234',
        'signature_pin': '5678',
      });
      final sanitized = json.decode(rawSanitized) as Map<String, dynamic>;

      expect(sanitized['email'], 'doc@creamed.local');
      expect(sanitized['password'], '[REDACTED]');
      expect(sanitized['current_password'], '[REDACTED]');
      expect(sanitized['pin'], '[REDACTED]');
      expect(sanitized['signature_pin'], '[REDACTED]');
    });

    test('PrescriptionsFormScreen.formatBloodPressure never emits incomplete slash strings', () {
      expect(PrescriptionsFormScreen.formatBloodPressure('120', ''), '');
      expect(PrescriptionsFormScreen.formatBloodPressure('', '80'), '');
      expect(PrescriptionsFormScreen.formatBloodPressure('', ''), '');
      expect(PrescriptionsFormScreen.formatBloodPressure('120', '80'), '120/80');
    });
  });

  group('Dark Mode & Clinical Record Overflow Regression Tests', () {
    testWidgets('ThemeMode.dark renders CreaMedPalette.dark surfaces on AppLayout and DashboardScreen', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final fakeApi = FakeApiService();
      fakeApi.responses['/statistics/overview'] = {
        'data': {
          'total_prescriptions': 12,
          'active_prescriptions': 8,
          'dispensed_prescriptions': 4,
          'total_patients_attended': 10,
          'total_medicaments_prescribed': 24,
          'total_units_prescribed': 48,
          'average_medicaments_per_prescription': 2.0,
        }
      };
      final storage = InMemoryAuthStorage();
      final themeProvider = ThemeProvider();
      await themeProvider.setThemeMode(ThemeMode.dark);
      final auth = AuthProvider(api: fakeApi, storage: storage);
      final stats = StatisticsProvider(statisticsService: StatisticsService(api: fakeApi));

      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const AppLayout(child: DashboardScreen()),
          ),
        ],
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<IAuthStorage>.value(value: storage),
            Provider<ISessionStorage>.value(value: storage),
            Provider<ISignaturePinStorage>.value(value: storage),
            ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<StatisticsProvider>.value(value: stats),
          ],
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            routerConfig: router,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, CreaMedPalette.dark.background);
    });

    testWidgets('ThemeMode.dark renders CreaMedPalette.dark surfaces on LoginScreen', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final auth = AuthProvider(api: FakeApiService(), storage: InMemoryAuthStorage());
      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: auth,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final loginScaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(loginScaffold.backgroundColor, CreaMedPalette.dark.background);
    });

    testWidgets('ThemeMode.dark renders CreaMedPalette.dark surfaces on PrescriptionDispensationsCard', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: Scaffold(
            body: PrescriptionDispensationsCard(
              medicaments: [
                PrescriptionMedicament(
                  id: 1,
                  activeIngredient: 'AMOXICILINA',
                  concentration: '500mg',
                  type: 'Capsulas',
                  group: 'Antibiotico',
                  medicamentQuantity: 21,
                  dispensedQuantity: 10,
                  remainingQuantity: 11,
                ),
              ],
              dispensations: [
                PrescriptionDispensationSummary(
                  id: 1,
                  mode: 'partial',
                  pharmacyName: 'Farmacia Central',
                  dispensedAt: '2026-12-01',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('AMOXICILINA'), findsOneWidget);
    });

    testWidgets('PatientClinicalRecordScreen renders examinations, appointments and media at 320x640 without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final fakeApi = FakeApiService();
      fakeApi.responses['/patients/5/clinical-record'] = {
        'data': {
          'patient': {
            'id': 5,
            'first_name': 'Carlos',
            'last_name': 'Mendoza',
            'identification': 'V-9876543',
            'email': 'carlos@example.com',
            'phone': ['0414-0000000'],
            'gender': 'male',
            'birth_date': '1988-05-10',
          },
          'summary': {
            'total_prescriptions': 3,
            'active_prescriptions': 1,
            'total_examinations': 1,
            'total_appointments': 1,
            'total_media': 1,
            'bmi': 24.5,
          },
          'known_allergies': ['Penicilina'],
          'vital_trends': [],
          'recent_prescriptions': [],
          'examinations': [
            {
              'id': 11,
              'patient_id': 5,
              'name': 'Hematología Completa',
              'type': 'laboratory',
              'status': 'completed',
              'laboratory_name': 'Lab Clínico Norte',
              'findings': 'Hemoglobina 14.2 g/dL normal.',
            }
          ],
          'appointments': [
            {
              'id': 22,
              'patient_id': 5,
              'status': 'scheduled',
              'reason': 'Control metabólico',
              'starts_at': '2026-12-20T09:00:00Z',
            }
          ],
          'media': [
            {
              'id': 33,
              'model_id': 5,
              'model_type': 'Patient',
              'category': 'rx',
              'title': 'Radiografía de Tórax PA',
              'filename': 'torax.jpg',
              'evolution_stage': 'before_treatment',
              'is_image': true,
              'stream_url': '',
              'download_url': '',
            }
          ],
        }
      };

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => PrescriptionsProvider(prescriptionService: PrescriptionService(api: fakeApi)),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: PatientClinicalRecordScreen(
                  patientId: 5,
                  patientService: PatientService(api: fakeApi),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Hematología Completa'), findsOneWidget);
      expect(find.text('Control metabólico'), findsOneWidget);
      expect(find.text('Radiografía de Tórax PA'), findsOneWidget);
    });
  });
}

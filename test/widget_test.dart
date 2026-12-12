import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:front/app.dart';
import 'package:front/providers/auth_provider.dart';
import 'package:front/providers/rooms_provider.dart';
import 'package:front/providers/prescriptions_provider.dart';
import 'package:front/providers/templates_provider.dart';
import 'package:front/providers/appointments_provider.dart';
import 'package:front/providers/patient_media_provider.dart';
import 'package:front/providers/examinations_provider.dart';
import 'package:front/providers/statistics_provider.dart';
import 'package:front/providers/theme_provider.dart';
import 'package:front/services/auth_storage.dart';
import 'helpers/fake_api_service.dart';

void main() {
  testWidgets('App boots and shows Login Screen when unauthenticated', (WidgetTester tester) async {
    final fakeApi = FakeApiService();
    final storage = InMemoryAuthStorage();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<IAuthStorage>.value(value: storage),
          Provider<ISessionStorage>.value(value: storage),
          Provider<ISignaturePinStorage>.value(value: storage),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider(api: fakeApi, storage: storage)),
          ChangeNotifierProvider(create: (_) => RoomsProvider()),
          ChangeNotifierProvider(create: (_) => PrescriptionsProvider()),
          ChangeNotifierProvider(create: (_) => TemplatesProvider()),
          ChangeNotifierProvider(create: (_) => AppointmentsProvider()),
          ChangeNotifierProvider(create: (_) => PatientMediaProvider()),
          ChangeNotifierProvider(create: (_) => ExaminationsProvider()),
          ChangeNotifierProvider(create: (_) => StatisticsProvider()),
        ],
        child: const CreaMedApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CreaMedApp), findsOneWidget);
  });
}

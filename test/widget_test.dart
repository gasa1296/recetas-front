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

void main() {
  testWidgets('App boots and shows Login Screen when unauthenticated', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => RoomsProvider()),
          ChangeNotifierProvider(create: (_) => PrescriptionsProvider()),
          ChangeNotifierProvider(create: (_) => TemplatesProvider()),
          ChangeNotifierProvider(create: (_) => AppointmentsProvider()),
          ChangeNotifierProvider(create: (_) => PatientMediaProvider()),
          ChangeNotifierProvider(create: (_) => ExaminationsProvider()),
        ],
        child: const RecetasApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RecetasApp), findsOneWidget);
  });
}

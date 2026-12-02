import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/rooms_provider.dart';
import 'providers/prescriptions_provider.dart';
import 'providers/templates_provider.dart';
import 'providers/appointments_provider.dart';
import 'providers/patient_media_provider.dart';
import 'providers/examinations_provider.dart';
import 'providers/statistics_provider.dart';
import 'providers/theme_provider.dart';
import 'app.dart';
// ignore: depend_on_referenced_packages
// import 'package:flutter_driver/driver_extension.dart';

// Dev-only: accept self-signed certificates while debugging only for local development hosts.
class DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.badCertificateCallback = (X509Certificate cert, String host, int port) {
      return host == 'localhost' || host == '127.0.0.1' || host == '10.0.2.2';
    };
    return client;
  }
}

Future<void> main() async {
  if (kDebugMode) {
    // enableFlutterDriverExtension();
  }
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load();
  } catch (_) {
    // Si .env no está empaquetado como asset, utiliza --dart-define o valores por defecto
  }
  await initializeDateFormatting('es', null);

  if (kDebugMode) {
    HttpOverrides.global = DevHttpOverrides();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..tryAutoLogin()),
        ChangeNotifierProvider(create: (_) => RoomsProvider()),
        ChangeNotifierProvider(create: (_) => PrescriptionsProvider()),
        ChangeNotifierProvider(create: (_) => TemplatesProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentsProvider()),
        ChangeNotifierProvider(create: (_) => PatientMediaProvider()),
        ChangeNotifierProvider(create: (_) => ExaminationsProvider()),
        ChangeNotifierProvider(create: (_) => StatisticsProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
      ],
      child: const CreaMedApp(),
    ),
  );
}

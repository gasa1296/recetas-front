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
import 'services/api_client.dart';
import 'services/api_service.dart';
import 'services/auth_storage.dart';
import 'app.dart';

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
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load();
  } catch (_) {
    // Si .env no está empaquetado como asset, utiliza --dart-define o valores por defecto
  }
  await initializeDateFormatting('es', null);

  if (kDebugMode && !kIsWeb) {
    HttpOverrides.global = DevHttpOverrides();
  }

  final authStorage = SecureAuthStorage();
  final apiClient = ApiService();

  runApp(
    MultiProvider(
      providers: [
        Provider<IAuthStorage>.value(value: authStorage),
        Provider<ISessionStorage>.value(value: authStorage),
        Provider<ISignaturePinStorage>.value(value: authStorage),
        Provider<IApiClient>.value(value: apiClient),
        Provider<IJsonApiClient>.value(value: apiClient),
        Provider<IMultipartApiClient>.value(value: apiClient),
        Provider<IBinaryDownloader>.value(value: apiClient),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(api: apiClient, storage: authStorage)..tryAutoLogin(),
        ),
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

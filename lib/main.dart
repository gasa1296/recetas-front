import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/rooms_provider.dart';
import 'providers/prescriptions_provider.dart';
import 'providers/templates_provider.dart';
import 'app.dart';

// Dev-only: accept self-signed certificates while debugging.
class DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    return client;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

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
      ],
      child: const RecetasApp(),
    ),
  );
}

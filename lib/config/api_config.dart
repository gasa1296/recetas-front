import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  ApiConfig._();

  static String validateReleaseUrl(String url, {bool isRelease = kReleaseMode}) {
    if (isRelease && !url.startsWith('https://')) {
      throw StateError('API_BASE_URL debe usar HTTPS en compilaciones de producción.');
    }
    return url;
  }

  static String get baseUrl {
    const defineUrl = String.fromEnvironment('API_BASE_URL');
    String url = defineUrl.isNotEmpty
        ? defineUrl
        : (dotenv.isInitialized ? dotenv.env['API_BASE_URL'] : null) ?? 'http://localhost:8000/api';
    url = url.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (!kIsWeb && Platform.isAndroid) {
      url = url.replaceAll('localhost', '10.0.2.2').replaceAll('127.0.0.1', '10.0.2.2');
    }
    return validateReleaseUrl(url);
  }

  static const Duration timeout = Duration(seconds: 30);
}

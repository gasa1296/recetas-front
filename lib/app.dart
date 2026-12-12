import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/rooms/rooms_index_screen.dart';
import 'screens/rooms/rooms_form_screen.dart';
import 'screens/prescriptions/prescriptions_index_screen.dart';
import 'screens/prescriptions/prescriptions_form_screen.dart';
import 'screens/prescriptions/prescriptions_show_screen.dart';
import 'screens/prescriptions/templates_index_screen.dart';
import 'screens/prescriptions/templates_form_screen.dart';
import 'screens/appointments/appointments_calendar_screen.dart';
import 'screens/patients/patient_media_screen.dart';
import 'screens/patients/patient_examinations_screen.dart';
import 'screens/patients/patient_clinical_record_screen.dart';
import 'screens/statistics/prescription_statistics_screen.dart';
import 'widgets/app_layout.dart';

class CreaMedApp extends StatefulWidget {
  const CreaMedApp({super.key});

  @override
  State<CreaMedApp> createState() => _CreaMedAppState();
}

class _CreaMedAppState extends State<CreaMedApp> {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = _buildRouter();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp.router(
      title: 'CreaMed',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }

  GoRouter _buildRouter() {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      refreshListenable: context.read<AuthProvider>(),
      redirect: (context, state) {
        final auth = context.read<AuthProvider>();
        final loc = state.matchedLocation;

        if (!auth.isInitialized) {
          return loc == '/splash' ? null : '/splash';
        }

        final isLoggedIn = auth.isAuthenticated;
        final isAuthRoute = loc == '/login' || loc == '/register';

        if (loc == '/splash') {
          return isLoggedIn ? '/' : '/login';
        }
        if (!isLoggedIn && !isAuthRoute) return '/login';
        if (isLoggedIn && isAuthRoute) return '/';
        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => AppLayout(child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
            GoRoute(
              path: '/rooms',
              builder: (context, state) => const RoomsIndexScreen(),
            ),
            GoRoute(
              path: '/rooms/create',
              builder: (context, state) => const RoomsFormScreen(),
            ),
            GoRoute(
              path: '/rooms/:id/edit',
              builder: (context, state) => RoomsFormScreen(
                id: int.tryParse(state.pathParameters['id'] ?? ''),
              ),
            ),
            GoRoute(
              path: '/appointments',
              builder: (context, state) => const AppointmentsCalendarScreen(),
            ),
            GoRoute(
              path: '/media',
              builder: (context, state) => const PatientMediaScreen(),
            ),
            GoRoute(
              path: '/patients/:id/media',
              builder: (context, state) => PatientMediaScreen(
                initialPatientId: int.tryParse(state.pathParameters['id'] ?? ''),
              ),
            ),
            GoRoute(
              path: '/examinations',
              builder: (context, state) => const PatientExaminationsScreen(),
            ),
            GoRoute(
              path: '/patients/:id/examinations',
              builder: (context, state) => PatientExaminationsScreen(
                initialPatientId: int.tryParse(state.pathParameters['id'] ?? ''),
              ),
            ),
            GoRoute(
              path: '/patients/:id/record',
              builder: (context, state) => PatientClinicalRecordScreen(
                patientId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
              ),
            ),
            GoRoute(
              path: '/statistics',
              builder: (context, state) => const PrescriptionStatisticsScreen(),
            ),
            GoRoute(
              path: '/prescriptions',
              builder: (context, state) => const PrescriptionsIndexScreen(),
            ),
            GoRoute(
              path: '/prescriptions/create',
              builder: (context, state) => PrescriptionsFormScreen(
                templateId: int.tryParse(state.uri.queryParameters['template_id'] ?? ''),
                patientId: int.tryParse(state.uri.queryParameters['patient_id'] ?? ''),
                roomId: int.tryParse(state.uri.queryParameters['room_id'] ?? ''),
              ),
            ),
            GoRoute(
              path: '/prescriptions/:id',
              builder: (context, state) => PrescriptionsShowScreen(
                id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
              ),
            ),
            GoRoute(
              path: '/prescriptions/:id/edit',
              builder: (context, state) => PrescriptionsFormScreen(
                id: int.tryParse(state.pathParameters['id'] ?? ''),
              ),
            ),
            GoRoute(
              path: '/templates',
              builder: (context, state) => const TemplatesIndexScreen(),
            ),
            GoRoute(
              path: '/templates/create',
              builder: (context, state) => const TemplatesFormScreen(),
            ),
            GoRoute(
              path: '/templates/:id/edit',
              builder: (context, state) => TemplatesFormScreen(
                id: int.tryParse(state.pathParameters['id'] ?? ''),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

typedef RecetasApp = CreaMedApp;

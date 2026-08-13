import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';

class AppLayout extends StatefulWidget {
  final Widget child;

  const AppLayout({super.key, required this.child});

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  bool _mobileMenuOpen = false;

  static const _navigation = [
    {'name': 'Dashboard', 'path': '/', 'icon': Icons.dashboard_outlined},
    {'name': 'Perfil', 'path': '/profile', 'icon': Icons.person_outlined},
    {'name': 'Consultorios', 'path': '/rooms', 'icon': Icons.local_hospital_outlined},
    {'name': 'Recetas', 'path': '/prescriptions', 'icon': Icons.description_outlined},
    {'name': 'Plantillas', 'path': '/templates', 'icon': Icons.folder_copy_outlined},
  ];

  bool _isActive(String path) {
    final current = GoRouterState.of(context).matchedLocation;
    if (path == '/') return current == '/';
    return current.startsWith(path);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isWide = MediaQuery.of(context).size.width >= 640;

    return Scaffold(
      backgroundColor: AppTheme.brandBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.brandSurface,
        elevation: 0,
        shadowColor: const Color(0x0A000000),
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Recetas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.brandPrimary,
            fontSize: 20,
          ),
        ),
        titleSpacing: 24,
        actions: [
          if (isWide) ..._navigation.map((item) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: TextButton.icon(
                onPressed: () => context.go(item['path'] as String),
                icon: Icon(
                  item['icon'] as IconData,
                  size: 18,
                  color: _isActive(item['path'] as String)
                      ? AppTheme.brandAccent
                      : AppTheme.brandTextSecondary,
                ),
                label: Text(
                  item['name'] as String,
                  style: TextStyle(
                    color: _isActive(item['path'] as String)
                        ? AppTheme.brandAccent
                        : AppTheme.brandTextSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: _isActive(item['path'] as String)
                      ? AppTheme.brandAccent.withValues(alpha: 0.08)
                      : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            );
          }),
          if (isWide && auth.user != null)
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 8),
              child: Center(
                child: Text(
                  '${auth.user!.firstName} ${auth.user!.lastName}',
                  style: const TextStyle(
                    color: AppTheme.brandTextSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          if (isWide)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: TextButton(
                onPressed: () async {
                  await auth.logout();
                  if (context.mounted) context.go('/login');
                },
                child: const Text(
                  'Cerrar sesión',
                  style: TextStyle(color: AppTheme.brandTextSecondary),
                ),
              ),
            ),
          if (!isWide)
            IconButton(
              icon: Icon(_mobileMenuOpen ? Icons.close : Icons.menu),
              onPressed: () => setState(() => _mobileMenuOpen = !_mobileMenuOpen),
            ),
        ],
      ),
      body: Column(
        children: [
          if (!isWide && _mobileMenuOpen)
            Container(
              color: AppTheme.brandSurface,
              child: Column(
                children: _navigation.map((item) {
                  return ListTile(
                    leading: Icon(
                      item['icon'] as IconData,
                      color: _isActive(item['path'] as String)
                          ? AppTheme.brandAccent
                          : AppTheme.brandTextSecondary,
                    ),
                    title: Text(
                      item['name'] as String,
                      style: TextStyle(
                        color: _isActive(item['path'] as String)
                            ? AppTheme.brandAccent
                            : AppTheme.brandText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    tileColor: _isActive(item['path'] as String)
                        ? AppTheme.brandAccent.withValues(alpha: 0.08)
                        : null,
                    onTap: () {
                      context.go(item['path'] as String);
                      setState(() => _mobileMenuOpen = false);
                    },
                  );
                }).toList(),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

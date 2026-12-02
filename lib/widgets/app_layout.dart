import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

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
    {'name': 'Citas', 'path': '/appointments', 'icon': Icons.calendar_month_outlined},
    {'name': 'Recetas', 'path': '/prescriptions', 'icon': Icons.description_outlined},
    {'name': 'Estadísticas', 'path': '/statistics', 'icon': Icons.bar_chart_outlined},
    {'name': 'Multimedia', 'path': '/media', 'icon': Icons.photo_library_outlined},
    {'name': 'Exámenes', 'path': '/examinations', 'icon': Icons.biotech_outlined},
    {'name': 'Consultorios', 'path': '/rooms', 'icon': Icons.local_hospital_outlined},
    {'name': 'Plantillas', 'path': '/templates', 'icon': Icons.folder_copy_outlined},
  ];

  bool _isActive(String path) {
    final current = GoRouterState.of(context).matchedLocation;
    if (path == '/') return current == '/';
    return current.startsWith(path);
  }

  String _getInitials(String? firstName, String? lastName) {
    final f = (firstName != null && firstName.isNotEmpty) ? firstName[0] : 'D';
    final l = (lastName != null && lastName.isNotEmpty) ? lastName[0] : 'R';
    return '$f$l'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1180;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        shadowColor: const Color(0x0A000000),
        surfaceTintColor: Colors.transparent,
        title: InkWell(
          onTap: () => context.go('/'),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.medical_services_outlined, color: AppTheme.brandAccent, size: 22),
                const SizedBox(width: 8),
                Text(
                  'CreaMed',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.brandPrimary,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
        titleSpacing: 16,
        actions: [
          // Navegación horizontal en pantallas amplias
          if (isDesktop)
            Flexible(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: _navigation.map((item) {
                    final active = _isActive(item['path'] as String);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: TextButton.icon(
                        onPressed: () => context.go(item['path'] as String),
                        icon: Icon(
                          item['icon'] as IconData,
                          size: 17,
                          color: active ? AppTheme.brandAccent : AppTheme.brandTextSecondary,
                        ),
                        label: Text(
                          item['name'] as String,
                          style: TextStyle(
                            color: active ? AppTheme.brandAccent : AppTheme.brandTextSecondary,
                            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: active
                              ? AppTheme.brandAccent.withValues(alpha: 0.08)
                              : Colors.transparent,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

          const SizedBox(width: 4),

          IconButton(
            icon: Icon(
              themeProvider.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 20,
            ),
            tooltip: themeProvider.isDarkMode ? 'Modo claro' : 'Modo oscuro',
            onPressed: () => themeProvider.toggleTheme(),
          ),

          const SizedBox(width: 4),

          // Menú desplegable del Perfil del Médico (sin overflow)
          if (auth.user != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: PopupMenuButton<String>(
                offset: const Offset(0, 48),
                tooltip: 'Cuenta del usuario',
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.brandAccent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.brandAccent.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: AppTheme.brandAccent,
                        child: Text(
                          _getInitials(auth.user?.firstName, auth.user?.lastName),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (width >= 1320) ...[
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 130),
                          child: Text(
                            '${auth.user!.firstName} ${auth.user!.lastName}',
                            style: const TextStyle(
                              color: AppTheme.brandText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_drop_down, size: 18, color: AppTheme.brandTextSecondary),
                    ],
                  ),
                ),
                onSelected: (value) async {
                  if (value == 'profile') {
                    context.go('/profile');
                  } else if (value == 'logout') {
                    await auth.logout();
                    if (context.mounted) context.go('/login');
                  }
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem<String>(
                    enabled: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${auth.user!.firstName} ${auth.user!.lastName}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.brandText),
                        ),
                        Text(
                          auth.user!.email,
                          style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'profile',
                    child: Row(
                      children: [
                        Icon(Icons.person_outline, size: 18, color: AppTheme.brandText),
                        SizedBox(width: 8),
                        Text('Mi Perfil'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 18, color: AppTheme.brandError),
                        SizedBox(width: 8),
                        Text('Cerrar sesión', style: TextStyle(color: AppTheme.brandError)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Botón de menú hamburguesa para pantallas medianas y móviles
          if (!isDesktop)
            IconButton(
              icon: Icon(_mobileMenuOpen ? Icons.close : Icons.menu),
              tooltip: 'Menú de navegación',
              onPressed: () => setState(() => _mobileMenuOpen = !_mobileMenuOpen),
            ),
        ],
      ),
      body: Column(
        children: [
          // Menú colapsable cuando la pantalla no es desktop amplio
          if (!isDesktop && _mobileMenuOpen)
            Container(
              color: AppTheme.brandSurface,
              constraints: const BoxConstraints(maxHeight: 420),
              child: ListView(
                shrinkWrap: true,
                children: [
                  ..._navigation.map((item) {
                    final active = _isActive(item['path'] as String);
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        item['icon'] as IconData,
                        color: active ? AppTheme.brandAccent : AppTheme.brandTextSecondary,
                        size: 20,
                      ),
                      title: Text(
                        item['name'] as String,
                        style: TextStyle(
                          color: active ? AppTheme.brandAccent : AppTheme.brandText,
                          fontWeight: active ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      tileColor: active ? AppTheme.brandAccent.withValues(alpha: 0.08) : null,
                      onTap: () {
                        context.go(item['path'] as String);
                        setState(() => _mobileMenuOpen = false);
                      },
                    );
                  }),
                  const Divider(height: 1),
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.person_outline, color: AppTheme.brandTextSecondary, size: 20),
                    title: const Text('Mi Perfil'),
                    onTap: () {
                      context.go('/profile');
                      setState(() => _mobileMenuOpen = false);
                    },
                  ),
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.logout, color: AppTheme.brandError, size: 20),
                    title: const Text('Cerrar sesión', style: TextStyle(color: AppTheme.brandError)),
                    onTap: () async {
                      setState(() => _mobileMenuOpen = false);
                      await auth.logout();
                      if (context.mounted) context.go('/login');
                    },
                  ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 24 : 12,
                vertical: isDesktop ? 24 : 14,
              ),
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

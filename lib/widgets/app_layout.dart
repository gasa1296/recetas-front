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
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1180;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.surface,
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
                Icon(Icons.medical_services_outlined, color: palette.accent, size: 22),
                const SizedBox(width: 8),
                Text(
                  'CreaMed',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
        titleSpacing: 16,
        actions: [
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
                          color: active ? palette.accent : palette.textSecondary,
                        ),
                        label: Text(
                          item['name'] as String,
                          style: TextStyle(
                            color: active ? palette.accent : palette.textSecondary,
                            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: active
                              ? palette.accent.withValues(alpha: 0.12)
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

          if (auth.user != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: PopupMenuButton<String>(
                offset: const Offset(0, 48),
                tooltip: 'Cuenta del usuario',
                color: palette.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: palette.accent.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: palette.accent,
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
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_drop_down, size: 18, color: palette.textSecondary),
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
                          style: TextStyle(fontWeight: FontWeight.bold, color: palette.textPrimary),
                        ),
                        Text(
                          auth.user!.email,
                          style: TextStyle(fontSize: 12, color: palette.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem<String>(
                    value: 'profile',
                    child: Row(
                      children: [
                        Icon(Icons.person_outline, size: 18, color: palette.textPrimary),
                        const SizedBox(width: 8),
                        Text('Mi Perfil', style: TextStyle(color: palette.textPrimary)),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 18, color: palette.error),
                        const SizedBox(width: 8),
                        Text('Cerrar sesión', style: TextStyle(color: palette.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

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
          if (!isDesktop && _mobileMenuOpen)
            Container(
              color: palette.surface,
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
                        color: active ? palette.accent : palette.textSecondary,
                        size: 20,
                      ),
                      title: Text(
                        item['name'] as String,
                        style: TextStyle(
                          color: active ? palette.accent : palette.textPrimary,
                          fontWeight: active ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      tileColor: active ? palette.accent.withValues(alpha: 0.1) : null,
                      onTap: () {
                        context.go(item['path'] as String);
                        setState(() => _mobileMenuOpen = false);
                      },
                    );
                  }),
                  Divider(height: 1, color: palette.border),
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.person_outline, color: palette.textSecondary, size: 20),
                    title: Text('Mi Perfil', style: TextStyle(color: palette.textPrimary)),
                    onTap: () {
                      context.go('/profile');
                      setState(() => _mobileMenuOpen = false);
                    },
                  ),
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.logout, color: palette.error, size: 20),
                    title: Text('Cerrar sesión', style: TextStyle(color: palette.error)),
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

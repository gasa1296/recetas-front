import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    final cards = [
      {
        'name': 'Perfil',
        'description': 'Administra tu información de perfil',
        'path': '/profile',
        'icon': Icons.person_outline,
        'color': Colors.blue,
      },
      {
        'name': 'Consultorios',
        'description': 'Administra los consultorios',
        'path': '/rooms',
        'icon': Icons.local_hospital_outlined,
        'color': Colors.green,
      },
      {
        'name': 'Recetas',
        'description': 'Crea y administra recetas médicas',
        'path': '/prescriptions',
        'icon': Icons.description_outlined,
        'color': Colors.red.shade400,
      },
      {
        'name': 'Plantillas',
        'description': 'Administra plantillas de recetas',
        'path': '/templates',
        'icon': Icons.folder_copy_outlined,
        'color': Colors.purple.shade400,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome, ${user?.firstName ?? ''} ${user?.lastName ?? ''}',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.brandPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Selecciona un módulo para comenzar',
          style: TextStyle(color: AppTheme.brandTextSecondary),
        ),
        const SizedBox(height: 32),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 700
                ? 3
                : constraints.maxWidth > 400
                    ? 2
                    : 1;

            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 2.2,
              children: cards.map((card) {
                return InkWell(
                  onTap: () => context.go(card['path'] as String),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.brandSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.brandBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: card['color'] as Color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            card['icon'] as IconData,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card['name'] as String,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.brandPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                card['description'] as String,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.brandTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

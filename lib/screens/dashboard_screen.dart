import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/statistics_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StatisticsProvider>().fetchStatistics();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final statsProvider = context.watch<StatisticsProvider>();
    final user = auth.user;
    final ov = statsProvider.overview;

    final initials = user != null
        ? '${user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : ''}${user.lastName.isNotEmpty ? user.lastName[0].toUpperCase() : ''}'
        : 'DR';

    final fullName = user != null ? '${user.firstName} ${user.lastName}'.trim() : 'Doctor';
    final specialty = user?.specialty?.name.isNotEmpty == true ? user!.specialty!.name : 'Médico General / Especialista';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Greeting Banner
        _buildHeroBanner(context, initials, fullName, specialty),
        const SizedBox(height: 24),

        // Resumen de Métricas KPI Rápidas
        _buildKpiSummary(ov),
        const SizedBox(height: 28),

        // Sección: Atención Médica y Prescripción
        _buildSectionTitle('ATENCIÓN CLÍNICA Y PRESCRIPCIÓN', 'Emisión de récipes, plantillas y agenda de consultas'),
        const SizedBox(height: 14),
        _buildCardsGrid([
          _ModuleCardData(
            title: 'Recetas Médicas',
            description: 'Emisión, firma electrónica y consulta de récipes médicos con código QR.',
            path: '/prescriptions',
            icon: Icons.receipt_long_outlined,
            color: const Color(0xFF0284C7),
            badge: '${ov.totalPrescriptions} emitidas',
          ),
          _ModuleCardData(
            title: 'Plantillas de Receta',
            description: 'Esquemas farmacológicos habituales para prescribir con un solo clic.',
            path: '/templates',
            icon: Icons.bookmark_outline,
            color: const Color(0xFF8B5CF6),
          ),
          _ModuleCardData(
            title: 'Agenda de Citas',
            description: 'Programación de consultas presenciales, horarios y control de pacientes.',
            path: '/appointments',
            icon: Icons.calendar_month_outlined,
            color: const Color(0xFF6366F1),
          ),
        ]),
        const SizedBox(height: 28),

        // Sección: Expediente y Estudios del Paciente
        _buildSectionTitle('EXPEDIENTE CLÍNICO', 'Historial paraclínico, exámenes y documentación multimedia'),
        const SizedBox(height: 14),
        _buildCardsGrid([
          _ModuleCardData(
            title: 'Estudios Clínicos',
            description: 'Laboratorio, imágenes y exámenes organizados por paciente con categorías.',
            path: '/examinations',
            icon: Icons.biotech_outlined,
            color: const Color(0xFF059669),
          ),
          _ModuleCardData(
            title: 'Expediente Multimedia',
            description: 'Galería médica de fotografías clínicas, radiografías y visor comparativo.',
            path: '/media',
            icon: Icons.photo_library_outlined,
            color: const Color(0xFFD97706),
          ),
        ]),
        const SizedBox(height: 28),

        // Sección: Infraestructura y Métricas
        _buildSectionTitle('GESTIÓN E INFRAESTRUCTURA', 'Salas de consulta, análisis estadístico y credenciales'),
        const SizedBox(height: 14),
        _buildCardsGrid([
          _ModuleCardData(
            title: 'Estadísticas de Prescripción',
            description: 'Métricas de principios activos, laboratorios y comportamiento de recetas.',
            path: '/statistics',
            icon: Icons.bar_chart_rounded,
            color: const Color(0xFF0D9488),
          ),
          _ModuleCardData(
            title: 'Consultorios Médicos',
            description: 'Sedes y salas de consulta para encabezados de recetas y control presencial.',
            path: '/rooms',
            icon: Icons.meeting_room_outlined,
            color: const Color(0xFF475569),
          ),
          _ModuleCardData(
            title: 'Perfil Profesional',
            description: 'Datos personales, registro MPPS, colegiatura y firma digital X.509.',
            path: '/profile',
            icon: Icons.badge_outlined,
            color: const Color(0xFF3B82F6),
          ),
        ]),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildHeroBanner(BuildContext context, String initials, String fullName, String specialty) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;
        final buttons = Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: () => context.go('/prescriptions/create'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nueva Receta'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.brandAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/appointments'),
              icon: const Icon(Icons.calendar_month, size: 18),
              label: const Text('Ver Agenda'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.brandPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        );

        if (isMobile) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.brandSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.brandBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.12),
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.brandAccent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dr(a). $fullName',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.brandPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            specialty,
                            style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.brandSuccess.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.security, size: 14, color: AppTheme.brandSuccess),
                      SizedBox(width: 4),
                      Text(
                        'Firma X.509 Activa',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.brandSuccess,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                buttons,
              ],
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.12),
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.brandAccent,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Bienvenido/a, Dr(a). $fullName',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.brandPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.brandSuccess.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.security, size: 14, color: AppTheme.brandSuccess),
                              SizedBox(width: 4),
                              Text(
                                'Firma X.509 Activa',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.brandSuccess,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      specialty,
                      style: const TextStyle(fontSize: 14, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Panel médico integral para la gestión de récipes electrónicos, agenda y expedientes clínicos.',
                      style: TextStyle(fontSize: 12, color: AppTheme.brandSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              buttons,
            ],
          ),
        );
      },
    );
  }

  Widget _buildKpiSummary(dynamic ov) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 750;
        final count = isWide ? 4 : 2;

        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: isWide ? 2.2 : 1.6,
          children: [
            _buildKpiMiniCard(
              label: 'Recetas Emitidas',
              value: '${ov.totalPrescriptions}',
              icon: Icons.receipt_long_outlined,
              color: const Color(0xFF0284C7),
            ),
            _buildKpiMiniCard(
              label: 'Pacientes Atendidos',
              value: '${ov.totalPatientsAttended}',
              icon: Icons.people_alt_outlined,
              color: const Color(0xFF059669),
            ),
            _buildKpiMiniCard(
              label: 'Fármacos Prescritos',
              value: '${ov.totalMedicamentsPrescribed}',
              icon: Icons.medication_outlined,
              color: const Color(0xFFD97706),
            ),
            _buildKpiMiniCard(
              label: 'Récipes Activos',
              value: '${ov.activePrescriptions}',
              icon: Icons.check_circle_outline,
              color: const Color(0xFF8B5CF6),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKpiMiniCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
                ),
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppTheme.brandSecondary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
        ),
      ],
    );
  }

  Widget _buildCardsGrid(List<_ModuleCardData> cards) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900
            ? 3
            : constraints.maxWidth > 550
                ? 2
                : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 130,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final card = cards[index];
            return InkWell(
              onTap: () => context.go(card.path),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.brandSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.brandBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: card.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(card.icon, color: card.color, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  card.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.brandPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (card.badge != null) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: card.color.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    card.badge!,
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: card.color),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: Text(
                              card.description,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.brandTextSecondary,
                                height: 1.3,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ModuleCardData {
  final String title;
  final String description;
  final String path;
  final IconData icon;
  final Color color;
  final String? badge;

  const _ModuleCardData({
    required this.title,
    required this.description,
    required this.path,
    required this.icon,
    required this.color,
    this.badge,
  });
}

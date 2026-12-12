import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/prescription_statistics.dart';
import '../../providers/statistics_provider.dart';

class PrescriptionStatisticsScreen extends StatefulWidget {
  const PrescriptionStatisticsScreen({super.key});

  @override
  State<PrescriptionStatisticsScreen> createState() => _PrescriptionStatisticsScreenState();
}

class _PrescriptionStatisticsScreenState extends State<PrescriptionStatisticsScreen> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<StatisticsProvider>().fetchStatistics();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final statsProvider = context.watch<StatisticsProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(statsProvider),
        const SizedBox(height: 20),
        if (statsProvider.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (statsProvider.error != null)
          Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 48, color: palette.error),
                  const SizedBox(height: 12),
                  Text(
                    statsProvider.error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: palette.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => statsProvider.fetchStatistics(),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          _buildPeriodSelector(statsProvider),
          const SizedBox(height: 20),
          _buildKpiGrid(statsProvider.overview),
          const SizedBox(height: 24),
          _buildDetailPanel(statsProvider),
        ],
      ],
    );
  }

  Widget _buildHeader(StatisticsProvider provider) {
    final palette = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final titleSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ANÁLISIS CLÍNICO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Estadísticas de Prescripción',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: palette.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Monitoreo del comportamiento de prescripción médica, principios activos y marcas sugeridas.',
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            ),
          ],
        );

        final actionBtn = OutlinedButton.icon(
          onPressed: provider.isLoading ? null : () => provider.fetchStatistics(),
          icon: provider.isLoading
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh, size: 18),
          label: const Text('Actualizar'),
          style: OutlinedButton.styleFrom(
            foregroundColor: palette.primary,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    titleSection,
                    const SizedBox(height: 16),
                    actionBtn,
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: titleSection),
                    const SizedBox(width: 16),
                    actionBtn,
                  ],
                ),
        );
      },
    );
  }

  Widget _buildPeriodSelector(StatisticsProvider provider) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Icon(Icons.date_range, color: palette.accent, size: 20),
          const SizedBox(width: 8),
          Text(
            'Período:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: palette.textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Todo el historial'),
                    selected: provider.period == StatPeriod.all,
                    onSelected: (_) => provider.setPeriod(StatPeriod.all),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Últimos 30 días'),
                    selected: provider.period == StatPeriod.days30,
                    onSelected: (_) => provider.setPeriod(StatPeriod.days30),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Últimos 90 días'),
                    selected: provider.period == StatPeriod.days90,
                    onSelected: (_) => provider.setPeriod(StatPeriod.days90),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Este Año'),
                    selected: provider.period == StatPeriod.year,
                    onSelected: (_) => provider.setPeriod(StatPeriod.year),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiGrid(StatisticsOverview ov) {
    final palette = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 750;
        final cardCount = isWide ? 4 : (constraints.maxWidth > 340 ? 2 : 1);

        return GridView.count(
          crossAxisCount: cardCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: isWide ? 1.6 : 1.2,
          children: [
            _buildKpiCard(
              title: 'Recetas Médicas',
              value: '${ov.totalPrescriptions}',
              subtitle: '${ov.activePrescriptions} activas · ${ov.dispensedPrescriptions} dispensadas',
              icon: Icons.receipt_long,
              color: palette.accent,
            ),
            _buildKpiCard(
              title: 'Pacientes Atendidos',
              value: '${ov.totalPatientsAttended}',
              subtitle: 'Con recetas emitidas',
              icon: Icons.people_alt_outlined,
              color: const Color(0xFF0284C7),
            ),
            _buildKpiCard(
              title: 'Fármacos Indicados',
              value: '${ov.totalMedicamentsPrescribed}',
              subtitle: '${ov.totalUnitsPrescribed} unidades totales',
              icon: Icons.medication,
              color: const Color(0xFF0D9488),
            ),
            _buildKpiCard(
              title: 'Promedio por Récipe',
              value: '${ov.averageMedicamentsPerPrescription}',
              subtitle: 'Fármacos por consulta',
              icon: Icons.pie_chart_outline,
              color: const Color(0xFF6366F1),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: palette.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: palette.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailPanel(StatisticsProvider provider) {
    final palette = context.palette;
    final tabs = [
      {'label': 'Principios Activos (${provider.medicaments.length})', 'icon': Icons.medication_outlined},
      {'label': 'Marcas Comerciales (${provider.brands.length})', 'icon': Icons.branding_watermark_outlined},
      {'label': 'Laboratorios (${provider.laboratories.length})', 'icon': Icons.business_outlined},
      {'label': 'Por Pacientes (${provider.patients.length})', 'icon': Icons.person_outline},
    ];

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: List.generate(tabs.length, (idx) {
                final isSelected = _selectedTab == idx;
                final tab = tabs[idx];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(
                      tab['icon'] as IconData,
                      size: 16,
                      color: isSelected ? Colors.white : palette.textSecondary,
                    ),
                    label: Text(tab['label'] as String),
                    selected: isSelected,
                    selectedColor: palette.accent,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : palette.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() => _selectedTab = idx),
                  ),
                );
              }),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: _buildActiveTabContent(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTabContent(StatisticsProvider provider) {
    switch (_selectedTab) {
      case 0:
        return _buildMedicamentsList(provider.medicaments);
      case 1:
        return _buildBrandsList(provider.brands);
      case 2:
        return _buildLaboratoriesList(provider.laboratories);
      case 3:
        return _buildPatientsList(provider.patients);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMedicamentsList(List<MedicamentStat> list) {
    final palette = context.palette;
    if (list.isEmpty) {
      return _buildEmptyTab('No hay registros de principios activos en el período seleccionado.');
    }

    return Column(
      children: List.generate(list.length, (index) {
        final item = list[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: palette.accent.withValues(alpha: 0.12),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: palette.accent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.activeIngredient,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: palette.textPrimary),
                    ),
                  ),
                  Text(
                    '${item.prescriptionCount} recetas (${item.percentage}%)',
                    style: TextStyle(fontSize: 12, color: palette.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: item.percentage / 100,
                  minHeight: 8,
                  backgroundColor: palette.surfaceMuted,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${item.type ?? 'Medicamento'} · ${item.group ?? 'Clínico'}',
                    style: TextStyle(fontSize: 11, color: palette.textSecondary),
                  ),
                  Text(
                    '${item.totalQuantity} unidades prescritas',
                    style: TextStyle(fontSize: 11, color: palette.textSecondary, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildBrandsList(List<BrandStat> list) {
    final palette = context.palette;
    if (list.isEmpty) {
      return _buildEmptyTab('No hay sugerencias comerciales registradas en este período.');
    }

    return Column(
      children: List.generate(list.length, (index) {
        final item = list[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: palette.warningBg,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: palette.warning),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.brandName,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: palette.textPrimary),
                    ),
                  ),
                  Text(
                    '${item.prescriptionCount} sugerencias (${item.percentage}%)',
                    style: TextStyle(fontSize: 12, color: palette.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: item.percentage / 100,
                  minHeight: 8,
                  backgroundColor: palette.surfaceMuted,
                  color: palette.warning,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.laboratoryName != null ? 'Laboratorio: ${item.laboratoryName}' : 'Sin laboratorio asociado',
                style: TextStyle(fontSize: 11, color: palette.textSecondary),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildLaboratoriesList(List<LaboratoryStat> list) {
    final palette = context.palette;
    if (list.isEmpty) {
      return _buildEmptyTab('No hay datos de laboratorios farmacéuticos en este período.');
    }

    return Column(
      children: List.generate(list.length, (index) {
        final item = list[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: palette.accent.withValues(alpha: 0.14),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: palette.accent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.laboratoryName,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: palette.textPrimary),
                    ),
                  ),
                  Text(
                    '${item.prescriptionCount} prescripciones (${item.percentage}%)',
                    style: TextStyle(fontSize: 12, color: palette.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: item.percentage / 100,
                  minHeight: 8,
                  backgroundColor: palette.surfaceMuted,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.country != null ? 'Origen: ${item.country}' : 'Fabricante',
                style: TextStyle(fontSize: 11, color: palette.textSecondary),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPatientsList(List<PatientStat> list) {
    final palette = context.palette;
    if (list.isEmpty) {
      return _buildEmptyTab('No hay recetas asociadas a pacientes en este período.');
    }

    return Column(
      children: List.generate(list.length, (index) {
        final item = list[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: palette.surfaceMuted,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: palette.accent.withValues(alpha: 0.12),
                child: Text(
                  item.patientName.isNotEmpty ? item.patientName[0].toUpperCase() : 'P',
                  style: TextStyle(fontWeight: FontWeight.bold, color: palette.accent),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.patientName,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: palette.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Cédula: ${item.identification ?? 'S/I'} · ${item.distinctMedicaments} fármaco(s) distinto(s)',
                      style: TextStyle(fontSize: 11, color: palette.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${item.prescriptionsCount} recetas',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: palette.accent),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildEmptyTab(String message) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.insert_chart_outlined, size: 36, color: palette.textSecondary),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: palette.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

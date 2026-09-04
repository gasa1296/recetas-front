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
      context.read<StatisticsProvider>().fetchStatistics();
    });
  }

  @override
  Widget build(BuildContext context) {
    final statsProvider = context.watch<StatisticsProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 48, color: AppTheme.brandError),
                  const SizedBox(height: 12),
                  Text(
                    statsProvider.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: AppTheme.brandText),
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
          // Selector de Período
          _buildPeriodSelector(statsProvider),
          const SizedBox(height: 20),

          // Tarjetas KPI
          _buildKpiGrid(statsProvider.overview),
          const SizedBox(height: 24),

          // Panel de Desglose Detallado
          _buildDetailPanel(statsProvider),
        ],
      ],
    );
  }

  Widget _buildHeader(StatisticsProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final titleSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ANÁLISIS CLÍNICO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.brandSecondary,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Estadísticas de Prescripción',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.brandPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Monitoreo del comportamiento de prescripción médica, principios activos y marcas sugeridas.',
              style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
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
            foregroundColor: AppTheme.brandPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: AppTheme.brandSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.brandBorder),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.date_range, color: AppTheme.brandAccent, size: 20),
          const SizedBox(width: 8),
          const Text(
            'Período:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.brandText),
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
              color: AppTheme.brandAccent,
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.brandBorder),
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
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.brandTextSecondary),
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
            style: const TextStyle(fontSize: 11, color: AppTheme.brandSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailPanel(StatisticsProvider provider) {
    final tabs = [
      {'label': 'Principios Activos (${provider.medicaments.length})', 'icon': Icons.medication_outlined},
      {'label': 'Marcas Comerciales (${provider.brands.length})', 'icon': Icons.branding_watermark_outlined},
      {'label': 'Laboratorios (${provider.laboratories.length})', 'icon': Icons.business_outlined},
      {'label': 'Por Pacientes (${provider.patients.length})', 'icon': Icons.person_outline},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pestañas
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
                      color: isSelected ? Colors.white : AppTheme.brandTextSecondary,
                    ),
                    label: Text(tab['label'] as String),
                    selected: isSelected,
                    selectedColor: AppTheme.brandAccent,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.brandText,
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

          // Contenido de la pestaña activa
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
                    backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.12),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.activeIngredient,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.brandText),
                    ),
                  ),
                  Text(
                    '${item.prescriptionCount} recetas (${item.percentage}%)',
                    style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: item.percentage / 100,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFF1F5F9),
                  color: AppTheme.brandAccent,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${item.type ?? 'Medicamento'} · ${item.group ?? 'Clínico'}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.brandSecondary),
                  ),
                  Text(
                    '${item.totalQuantity} unidades prescritas',
                    style: const TextStyle(fontSize: 11, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w500),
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
                    backgroundColor: Colors.amber.shade100,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.brandName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.brandText),
                    ),
                  ),
                  Text(
                    '${item.prescriptionCount} sugerencias (${item.percentage}%)',
                    style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: item.percentage / 100,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFF1F5F9),
                  color: Colors.amber.shade700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.laboratoryName != null ? 'Laboratorio: ${item.laboratoryName}' : 'Sin laboratorio asociado',
                style: const TextStyle(fontSize: 11, color: AppTheme.brandSecondary),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildLaboratoriesList(List<LaboratoryStat> list) {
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
                    backgroundColor: Colors.indigo.shade100,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.indigo.shade900),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.laboratoryName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.brandText),
                    ),
                  ),
                  Text(
                    '${item.prescriptionCount} prescripciones (${item.percentage}%)',
                    style: const TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: item.percentage / 100,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFF1F5F9),
                  color: Colors.indigo.shade600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.country != null ? 'Origen: ${item.country}' : 'Fabricante',
                style: const TextStyle(fontSize: 11, color: AppTheme.brandSecondary),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPatientsList(List<PatientStat> list) {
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
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.12),
                child: Text(
                  item.patientName.isNotEmpty ? item.patientName[0].toUpperCase() : 'P',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.patientName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.brandText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Cédula: ${item.identification ?? 'S/I'} · ${item.distinctMedicaments} fármaco(s) distinto(s)',
                      style: const TextStyle(fontSize: 11, color: AppTheme.brandTextSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.brandAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${item.prescriptionsCount} recetas',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildEmptyTab(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.insert_chart_outlined, size: 36, color: AppTheme.brandSecondary),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(color: AppTheme.brandTextSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

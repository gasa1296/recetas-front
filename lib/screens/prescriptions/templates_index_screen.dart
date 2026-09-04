import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/prescription_template.dart';
import '../../providers/templates_provider.dart';

class TemplatesIndexScreen extends StatefulWidget {
  const TemplatesIndexScreen({super.key});

  @override
  State<TemplatesIndexScreen> createState() => _TemplatesIndexScreenState();
}

class _TemplatesIndexScreenState extends State<TemplatesIndexScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TemplatesProvider>().fetchTemplates();
    });
  }

  Future<void> _deleteTemplate(PrescriptionTemplate template) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.brandError, size: 24),
            SizedBox(width: 8),
            Text('Eliminar Plantilla'),
          ],
        ),
        content: Text('¿Estás seguro de que deseas eliminar permanentemente la plantilla "${template.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandError,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<TemplatesProvider>().removeTemplate(template.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Plantilla "${template.name}" eliminada.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TemplatesProvider>();
    final items = provider.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(items.length),
        const SizedBox(height: 24),

        if (provider.loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (items.isEmpty)
          _buildEmptyState()
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 950
                  ? 3
                  : constraints.maxWidth > 600
                      ? 2
                      : 1;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 270,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) => _buildTemplateCard(items[index]),
              );
            },
          ),
      ],
    );
  }

  Widget _buildHeader(int count) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final titleSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'ESQUEMAS FARMACOLÓGICOS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.brandSecondary,
                    letterSpacing: 1.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.brandAccent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$count plantilla(s)',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Plantillas de Prescripción',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
            ),
            const SizedBox(height: 4),
            const Text(
              'Preconfigura combinaciones de medicamentos y dosificaciones frecuentes para prescribir con un solo clic.',
              style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
            ),
          ],
        );

        final actionBtn = ElevatedButton.icon(
          onPressed: () => context.go('/templates/create'),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Nueva Plantilla'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.brandAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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

  Widget _buildTemplateCard(PrescriptionTemplate template) {
    final meds = template.medicaments ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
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
                radius: 20,
                backgroundColor: const Color(0xFFE0E7FF),
                child: const Icon(Icons.bookmark_outline, color: AppTheme.brandAccent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name ?? 'Sin nombre',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${meds.length} medicamento(s) configurado(s)',
                      style: const TextStyle(fontSize: 12, color: AppTheme.brandSecondary, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Chips de medicamentos previsualizados
          Expanded(
            child: meds.isEmpty
                ? const Text(
                    'No tiene medicamentos asociados.',
                    style: TextStyle(fontSize: 12, color: AppTheme.brandTextSecondary, fontStyle: FontStyle.italic),
                  )
                : SingleChildScrollView(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: meds.take(4).map((m) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            m.activeIngredient,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.brandText),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList()
                        ..addAll(
                          meds.length > 4
                              ? [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.brandAccent.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '+${meds.length - 4} más',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.brandAccent),
                                    ),
                                  ),
                                ]
                              : [],
                        ),
                    ),
                  ),
          ),

          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/prescriptions/create?template_id=${template.id}'),
                  icon: const Icon(Icons.receipt_long, size: 14),
                  label: const Text('Usar en Receta'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.brandAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => context.go('/templates/${template.id}/edit'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.brandPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Icon(Icons.edit_outlined, size: 16),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.brandError),
                tooltip: 'Eliminar plantilla',
                onPressed: () => _deleteTemplate(template),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: AppTheme.brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.brandBorder),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppTheme.brandAccent.withValues(alpha: 0.12),
            child: const Icon(Icons.bookmark_outline, size: 36, color: AppTheme.brandAccent),
          ),
          const SizedBox(height: 16),
          const Text(
            'No hay plantillas de receta creadas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
          ),
          const SizedBox(height: 6),
          const Text(
            'Crea esquemas de tratamiento habituales para agregarlos en segundos al atender pacientes.',
            style: TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.go('/templates/create'),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Crear Primera Plantilla'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brandAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }
}

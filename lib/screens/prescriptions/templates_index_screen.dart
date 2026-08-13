import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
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

  Future<void> _deleteTemplate(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar esta plantilla?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: AppTheme.brandError)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<TemplatesProvider>().removeTemplate(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TemplatesProvider>();
    final items = provider.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Plantillas de recetas',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
            ),
            ElevatedButton(
              onPressed: () => context.go('/templates/create'),
              child: const Text('Crear plantilla'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (provider.loading)
          const Center(child: Padding(
            padding: EdgeInsets.all(48),
            child: CircularProgressIndicator(),
          ))
        else if (items.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Text('No se encontraron plantillas.', style: TextStyle(color: AppTheme.brandTextSecondary)),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 700 ? 3 : constraints.maxWidth > 450 ? 2 : 1;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: constraints.maxWidth > 700 ? 1.5 : 2.5,
                children: items.map((template) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.brandSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.brandBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          template.name ?? '',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
                        ),
                        const SizedBox(height: 4),
                        if (template.room != null)
                          Text(
                            template.room!.name,
                            style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
                          ),
                        Text(
                          '${template.medicaments?.length ?? 0} medicamento(s)',
                          style: const TextStyle(fontSize: 13),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => context.go('/templates/${template.id}/edit'),
                              child: const Text('Editar'),
                            ),
                            TextButton(
                              onPressed: () => _deleteTemplate(template.id!),
                              child: const Text('Eliminar', style: TextStyle(color: AppTheme.brandError)),
                            ),
                          ],
                        ),
                      ],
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

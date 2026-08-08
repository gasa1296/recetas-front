import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/rooms_provider.dart';

class RoomsIndexScreen extends StatefulWidget {
  const RoomsIndexScreen({super.key});

  @override
  State<RoomsIndexScreen> createState() => _RoomsIndexScreenState();
}

class _RoomsIndexScreenState extends State<RoomsIndexScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RoomsProvider>().fetchRooms();
    });
  }

  Future<void> _deleteRoom(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este consultorio?'),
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
      await context.read<RoomsProvider>().removeRoom(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomsProvider = context.watch<RoomsProvider>();
    final items = roomsProvider.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Consultorios',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.brandPrimary),
            ),
            ElevatedButton(
              onPressed: () => context.go('/rooms/create'),
              child: const Text('Crear consultorio'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (roomsProvider.loading)
          const Center(child: Padding(
            padding: EdgeInsets.all(48),
            child: CircularProgressIndicator(),
          ))
        else if (items.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Text('No se encontraron consultorios.', style: TextStyle(color: AppTheme.brandTextSecondary)),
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
                children: items.map((room) {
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
                          room.name,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.brandPrimary),
                        ),
                        Text(
                          room.identification,
                          style: const TextStyle(fontSize: 13, color: AppTheme.brandTextSecondary),
                        ),
                        if (room.zip.isNotEmpty)
                          Text(room.zip, style: const TextStyle(fontSize: 13)),
                        if (room.address.isNotEmpty)
                          Text(room.address, style: const TextStyle(fontSize: 13)),
                        if (room.phone.isNotEmpty)
                          Text(room.phone.join(', '), style: const TextStyle(fontSize: 13)),
                        const Spacer(),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => context.go('/rooms/${room.id}/edit'),
                              child: const Text('Editar'),
                            ),
                            TextButton(
                              onPressed: () => _deleteRoom(room.id!),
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

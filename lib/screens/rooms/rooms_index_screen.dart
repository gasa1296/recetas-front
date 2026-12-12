import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/room.dart';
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
      if (mounted) {
        context.read<RoomsProvider>().fetchRooms();
      }
    });
  }

  Future<void> _deleteRoom(Room room) async {
    final palette = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: palette.error, size: 24),
            const SizedBox(width: 8),
            const Text('Eliminar Consultorio'),
          ],
        ),
        content: Text('¿Estás seguro de que deseas eliminar permanentemente el consultorio "${room.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<RoomsProvider>().removeRoom(room.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Consultorio "${room.name}" eliminado correctamente.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomsProvider = context.watch<RoomsProvider>();
    final items = roomsProvider.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(items.length),
        const SizedBox(height: 24),
        if (roomsProvider.loading)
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
                  mainAxisExtent: 260,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) => _buildRoomCard(items[index]),
              );
            },
          ),
      ],
    );
  }

  Widget _buildHeader(int count) {
    final palette = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 650;

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'SEDES Y CONSULTORIOS',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textSecondary,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: palette.accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$count',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: palette.accent),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Consultorios Médicos',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: palette.primary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.go('/rooms/create'),
                      icon: Icon(Icons.add_circle, color: palette.accent, size: 32),
                      tooltip: 'Nuevo Consultorio',
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Espacios de atención clínica y consulta presencial.',
                  style: TextStyle(fontSize: 12, color: palette.textSecondary),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'SEDES Y CONSULTORIOS',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textSecondary,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: palette.accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$count registrado(s)',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: palette.accent),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Consultorios Médicos',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: palette.primary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Espacios de atención clínica y consulta presencial para emisión de recetas y agenda.',
                            style: TextStyle(fontSize: 13, color: palette.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.go('/rooms/create'),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Nuevo Consultorio'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRoomCard(Room room) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: palette.accent.withValues(alpha: 0.12),
                child: Icon(Icons.meeting_room_outlined, color: palette.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: palette.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Código: ${room.identification}',
                      style: TextStyle(fontSize: 11, color: palette.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined, size: 16, color: palette.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        room.address.isNotEmpty ? room.address : 'Sin dirección especificada',
                        style: TextStyle(fontSize: 12, color: palette.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (room.zip.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.markunread_mailbox_outlined, size: 16, color: palette.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        'C.P.: ${room.zip}',
                        style: TextStyle(fontSize: 12, color: palette.textSecondary),
                      ),
                    ],
                  ),
                ],
                if (room.phone.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined, size: 16, color: palette.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          room.phone.join(' · '),
                          style: TextStyle(fontSize: 12, color: palette.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: () => context.go('/rooms/${room.id}/edit'),
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: const Text('Editar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.delete_outline, size: 18, color: palette.error),
                tooltip: 'Eliminar consultorio',
                onPressed: () => _deleteRoom(room),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final palette = context.palette;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: palette.accent.withValues(alpha: 0.12),
            child: Icon(Icons.meeting_room_outlined, size: 36, color: palette.accent),
          ),
          const SizedBox(height: 16),
          Text(
            'No hay consultorios registrados',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: palette.primary),
          ),
          const SizedBox(height: 6),
          Text(
            'Agrega las salas o sedes médicas donde realizas consultas y emites récipes.',
            style: TextStyle(fontSize: 13, color: palette.textSecondary),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.go('/rooms/create'),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Crear Primer Consultorio'),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.accent,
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

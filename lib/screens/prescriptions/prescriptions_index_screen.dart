import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/prescription.dart';
import '../../providers/auth_provider.dart';
import '../../providers/prescriptions_provider.dart';
import '../../widgets/signature_pad_dialog.dart';
import 'widgets/prescription_data_table.dart';
import 'widgets/prescription_filters_bar.dart';

class PrescriptionsIndexScreen extends StatefulWidget {
  const PrescriptionsIndexScreen({super.key});

  @override
  State<PrescriptionsIndexScreen> createState() => _PrescriptionsIndexScreenState();
}

class _PrescriptionsIndexScreenState extends State<PrescriptionsIndexScreen> {
  String _searchQuery = '';
  int? _selectedStatusFilter;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PrescriptionsProvider>().fetchPrescriptions(page: 1, clearStatus: true, clearSearch: true);
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onStatusFilterSelected(int? status) {
    setState(() => _selectedStatusFilter = status);
    final provider = context.read<PrescriptionsProvider>();
    if (status == null) {
      provider.fetchPrescriptions(page: 1, clearStatus: true);
    } else {
      provider.fetchPrescriptions(page: 1, status: status);
    }
  }

  void _onSearchChanged(String val) {
    setState(() => _searchQuery = val.trim());
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        final provider = context.read<PrescriptionsProvider>();
        if (_searchQuery.isEmpty) {
          provider.fetchPrescriptions(page: 1, clearSearch: true);
        } else {
          provider.fetchPrescriptions(page: 1, search: _searchQuery);
        }
      }
    });
  }

  Future<void> _deletePrescription(Prescription p) async {
    final palette = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: palette.error, size: 24),
            const SizedBox(width: 8),
            const Text('Eliminar Borrador'),
          ],
        ),
        content: Text(
          '¿Estás seguro de que deseas eliminar permanentemente el borrador #${p.id} para "${p.patient?.firstName ?? ''} ${p.patient?.lastName ?? ''}"?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar Borrador'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      try {
        await context.read<PrescriptionsProvider>().removePrescription(p.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: palette.primary,
              content: Text('Borrador #${p.id} eliminado correctamente.'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: palette.error,
              content: Text('Error al eliminar borrador: $e'),
            ),
          );
        }
      }
    }
  }

  Future<void> _nullPrescription(Prescription p) async {
    final palette = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: palette.warning, size: 24),
            const SizedBox(width: 8),
            const Text('Anular Receta Médica'),
          ],
        ),
        content: Text(
          '¿Estás seguro de que deseas anular la receta activa #${p.id} de "${p.patient?.firstName ?? ''} ${p.patient?.lastName ?? ''}"?\n\nEsta acción revocará su código QR y no podrá ser dispensada.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.warning,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Anular Receta'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<PrescriptionsProvider>().nullPrescription(p.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: palette.warning,
              content: Text('Receta #${p.id} anulada correctamente.'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: palette.error,
              content: Text('Error al anular receta: $e'),
            ),
          );
        }
      }
    }
  }

  Future<void> _printPrescription(Prescription p) async {
    try {
      final bytes = await context.read<PrescriptionsProvider>().getPrescriptionFile(p.id!);
      await Printing.layoutPdf(onLayout: (_) => bytes);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: context.palette.error,
            content: Text('Error al preparar impresión: $e'),
          ),
        );
      }
    }
  }

  Future<void> _resendPrescription(Prescription p) async {
    final palette = context.palette;
    final patientEmail = p.patient?.email;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.send_rounded, color: palette.accent, size: 24),
            const SizedBox(width: 8),
            const Text('Reenviar Receta al Paciente'),
          ],
        ),
        content: Text(
          patientEmail != null && patientEmail.isNotEmpty
              ? '¿Desea reenviar la receta médica #${p.id} y el documento PDF firmado al correo del paciente ($patientEmail)?'
              : 'El paciente "${p.patient?.firstName ?? ''} ${p.patient?.lastName ?? ''}" no tiene un correo electrónico registrado en su ficha. Para reenviarle la receta, actualice sus datos.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          if (patientEmail != null && patientEmail.isNotEmpty)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.send_rounded, size: 16),
              onPressed: () => Navigator.pop(ctx, true),
              label: const Text('Reenviar'),
            ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<PrescriptionsProvider>().resendPrescription(p.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: palette.success,
              content: Text('¡Receta #${p.id} reenviada con éxito a $patientEmail!'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: palette.error,
              content: Text('Error al reenviar receta: $e'),
            ),
          );
        }
      }
    }
  }

  Future<void> _handleSignAndEmit(Prescription p) async {
    final palette = context.palette;
    final auth = context.read<AuthProvider>();
    final prescriptionsProvider = context.read<PrescriptionsProvider>();
    final result = await showDialog<SignatureResult>(
      context: context,
      builder: (ctx) => SignaturePadDialog(
        initialSavedSignature: auth.user?.savedSignature,
      ),
    );

    if (result != null && mounted) {
      try {
        await prescriptionsProvider.finishPrescription(
          p.id!,
          signature: result.signature,
          saveSignature: result.saveToProfile,
        );

        if (result.saveToProfile) {
          await auth.fetchProfile();
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: palette.success,
              content: Text('Receta #${p.id} firmada y emitida exitosamente.'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: palette.error,
              content: Text('Error al emitir receta: $e'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PrescriptionsProvider>();
    final allItems = provider.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(provider.total),
        const SizedBox(height: 20),
        PrescriptionFiltersBar(
          selectedStatusFilter: _selectedStatusFilter,
          totalCount: provider.total,
          filteredCount: allItems.length,
          onSearchChanged: _onSearchChanged,
          onStatusSelected: _onStatusFilterSelected,
        ),
        const SizedBox(height: 20),
        if (provider.loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (allItems.isEmpty)
          _buildEmptyState(
            _searchQuery.isNotEmpty
                ? 'No hay recetas que coincidan con la búsqueda'
                : (_selectedStatusFilter == 0
                    ? 'No tienes borradores pendientes'
                    : 'No se encontraron recetas emitidas'),
            _searchQuery.isNotEmpty
                ? 'Intenta ajustar los términos de búsqueda o filtros de estado.'
                : (_selectedStatusFilter == 0
                    ? 'Todas las recetas han sido emitidas o aún no has creado borradores.'
                    : 'Crea una nueva prescripción para comenzar el historial médico.'),
          )
        else
          PrescriptionDataTable(
            items: allItems,
            provider: provider,
            onSignAndEmit: _handleSignAndEmit,
            onDelete: _deletePrescription,
            onResend: _resendPrescription,
            onPrint: _printPrescription,
            onNull: _nullPrescription,
          ),
      ],
    );
  }

  Widget _buildHeader(int totalCount) {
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
                                'RECETARIO CLÍNICO',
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
                                  '$totalCount',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: palette.accent),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Recetas Médicas',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: palette.primary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.go('/prescriptions/create'),
                      icon: Icon(Icons.add_circle, color: palette.accent, size: 32),
                      tooltip: 'Nueva Receta',
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Historial de récipes prescritos y firmados electrónicamente.',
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
                                'RECETARIO CLÍNICO',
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
                                  '$totalCount prescripción(es)',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: palette.accent),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Recetas Médicas',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: palette.primary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Historial de récipes prescritos, firmados electrónicamente con certificado X.509 y código QR.',
                            style: TextStyle(fontSize: 13, color: palette.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.go('/prescriptions/create'),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Nueva Receta'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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

  Widget _buildEmptyState(String title, String subtitle) {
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
            child: Icon(Icons.receipt_long, size: 36, color: palette.accent),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: palette.primary),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(fontSize: 13, color: palette.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.go('/prescriptions/create'),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Crear Nueva Receta'),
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_loading_indicator.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_detail_cubit.dart';

class VehicleDetailScreen extends StatefulWidget {
  const VehicleDetailScreen({super.key});

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VehicleDetailCubit, VehicleDetailState>(
      builder: (context, state) {
        final title = state is VehicleDetailLoaded
            ? '${state.vehicle.brandName ?? ''} ${state.vehicle.modelName ?? ''}'
                  .trim()
            : 'Vehicle Details';

        return DarkScaffold(
          title: title,
          actions: [
            if (state is VehicleDetailLoaded) ...[
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.glowBlue,
                  size: 22,
                ),
                onPressed: _isDeleting ? null : () => _openEdit(state.vehicle),
              ),
              IconButton(
                icon: _isDeleting
                    ? const TireLoadingIndicator(
                        size: 20,
                        color: AppColors.error,
                      )
                    : const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                        size: 22,
                      ),
                onPressed: _isDeleting
                    ? null
                    : () => _confirmDelete(state.vehicle.id),
              ),
            ],
          ],
          body: _buildBody(state),
        );
      },
    );
  }

  Future<void> _openEdit(VehicleModel vehicle) async {
    final savedVehicle = await context.push<VehicleModel>(
      '/customer/vehicles/add',
      extra: vehicle,
    );
    if (savedVehicle != null && mounted) {
      context.read<VehicleDetailCubit>().loadVehicle(savedVehicle.id);
    }
  }

  Future<void> _confirmDelete(String vehicleId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Vehicle',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'This will permanently delete this vehicle and its history. '
          'This action cannot be undone.',
          style: TextStyle(color: Color(0xFF9CA3AF), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    final errorMessage = await context.read<VehicleDetailCubit>().deleteVehicle(
      vehicleId,
    );
    if (!mounted) return;

    if (errorMessage == null) {
      // Tell the My Vehicles list (a separate screen/cubit instance) that a
      // vehicle was removed, so it knows to reload instead of showing a
      // deleted vehicle until the user manually refreshes.
      context.pop(true);
      return;
    }

    setState(() => _isDeleting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage), backgroundColor: AppColors.error),
    );
  }

  Widget _buildBody(VehicleDetailState state) {
    if (state is VehicleDetailLoading) return const LoadingIndicator();
    if (state is VehicleDetailError) {
      return Center(
        child: Text(
          state.message,
          style: const TextStyle(color: AppColors.error),
        ),
      );
    }
    if (state is VehicleDetailLoaded) {
      final v = state.vehicle;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Vehicle image / fallback ─────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: double.infinity,
                height: 200,
                child: v.imageUrl != null
                    ? Image.network(
                        v.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            _VehicleFallback(v.brandName),
                      )
                    : _VehicleFallback(v.brandName),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '${v.brandName ?? ''} ${v.modelName ?? ''}'.trim(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${v.year} · ${v.plateNumber ?? '—'}',
              style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 15),
            ),
            const SizedBox(height: 20),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SPECIFICATIONS',
                    style: TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.palette_outlined,
                    label: 'Color',
                    value: v.colorName ?? '—',
                  ),
                  _DetailRow(
                    icon: Icons.settings_outlined,
                    label: 'Transmission',
                    value: v.transmissionTypeName ?? '—',
                  ),
                  _DetailRow(
                    icon: Icons.speed_outlined,
                    label: 'Mileage',
                    value: '${v.mileage} km',
                    isLast: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _VehicleFallback extends StatelessWidget {
  final String? brandName;
  const _VehicleFallback(this.brandName);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111827), AppColors.glowBlue],
        ),
      ),
      child: const Icon(
        Icons.directions_car_rounded,
        size: 64,
        color: Colors.white54,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF6B7280)),
              const SizedBox(width: 12),
              Text(
                label,
                style: const TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
              ),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            color: AppColors.darkBorder.withValues(alpha: 0.5),
          ),
      ],
    );
  }
}

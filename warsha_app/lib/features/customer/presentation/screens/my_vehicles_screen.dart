import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';

class MyVehiclesScreen extends StatelessWidget {
  const MyVehiclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: const Text(
                'My Vehicles',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              child: BlocBuilder<VehicleListCubit, VehicleListState>(
                builder: (context, state) {
                  if (state is VehicleListLoading) {
                    return const LoadingIndicator();
                  }
                  if (state is VehicleListError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.message, style: const TextStyle(color: Colors.red)),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => context.read<VehicleListCubit>().loadVehicles(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (state is VehicleListLoaded) {
                    if (state.vehicles.isEmpty) {
                      return const EmptyState(
                        icon: Icons.directions_car_outlined,
                        message: 'No vehicles yet',
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      itemCount: state.vehicles.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 16),
                      itemBuilder: (context, index) => _VehicleCard(
                        vehicle: state.vehicles[index],
                        onTap: () => context.push('/customer/vehicles/${state.vehicles[index].id}'),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => context.push('/customer/vehicles/add'),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  final VoidCallback onTap;

  const _VehicleCard({required this.vehicle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 140,
              color: const Color(0xFFF3F4F6),
              child: vehicle.imageUrl != null
                  ? Image.network(vehicle.imageUrl!, fit: BoxFit.cover)
                  : const Icon(Icons.directions_car, size: 48, color: Color(0xFF9CA3AF)),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${vehicle.brandName ?? ''} ${vehicle.modelName ?? ''}'.trim(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${vehicle.year} — ${vehicle.plateNumber}',
                    style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (vehicle.colorName != null)
                        _Tag(label: vehicle.colorName!),
                      if (vehicle.fuelTypeName != null)
                        _Tag(label: vehicle.fuelTypeName!),
                      if (vehicle.transmissionTypeName != null)
                        _Tag(label: vehicle.transmissionTypeName!),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.speed, size: 15, color: Color(0xFF6B7280)),
                      const SizedBox(width: 6),
                      Text(
                        '${vehicle.mileage} km',
                        style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

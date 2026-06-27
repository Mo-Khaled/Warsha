import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_search_cubit.dart';

class WorkshopSearchScreen extends StatefulWidget {
  const WorkshopSearchScreen({super.key});

  @override
  State<WorkshopSearchScreen> createState() => _WorkshopSearchScreenState();
}

class _WorkshopSearchScreenState extends State<WorkshopSearchScreen> {
  final _searchController = TextEditingController();
  bool _isNearbyMode = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Find a Workshop',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.48),
            ),
            const SizedBox(height: 16),
            if (!_isNearbyMode)
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _searchController,
                      hint: 'Search workshops...',
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _onSearch,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFF111111),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.search, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                _TabChip(
                  label: 'Search by Name',
                  isActive: !_isNearbyMode,
                  onTap: () => setState(() => _isNearbyMode = false),
                ),
                const SizedBox(width: 8),
                _TabChip(
                  label: 'Nearby',
                  isActive: _isNearbyMode,
                  onTap: _onNearby,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<WorkshopSearchCubit, WorkshopSearchState>(
                builder: (context, state) {
                  if (state is WorkshopSearchLoading) return const LoadingIndicator();
                  if (state is WorkshopSearchError) {
                    return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                  }
                  if (state is WorkshopSearchLoaded) {
                    if (state.workshops.isEmpty) {
                      return const EmptyState(icon: Icons.store_outlined, message: 'No workshops found');
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.workshops.length} workshops found',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.separated(
                            itemCount: state.workshops.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 12),
                            itemBuilder: (context, index) => _WorkshopCard(
                              workshop: state.workshops[index],
                              onTap: () => context.push('/customer/workshops/${state.workshops[index].id}'),
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                  return EmptyState(
                    icon: _isNearbyMode ? Icons.location_on_outlined : Icons.search,
                    message: _isNearbyMode ? 'Tap "Nearby" to find workshops near you' : 'Search for workshops by name',
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      context.read<WorkshopSearchCubit>().search(query: query);
    }
  }

  Future<void> _onNearby() async {
    setState(() => _isNearbyMode = true);

    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final requested = await Geolocator.requestPermission();
      if (requested == LocationPermission.denied || requested == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission is required for nearby search')),
        );
        return;
      }
    }

    if (!await Geolocator.isLocationServiceEnabled()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enable location services')),
      );
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
    );
    if (!mounted) return;
    context.read<WorkshopSearchCubit>().searchNearby(position.latitude, position.longitude);
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _TabChip({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF2563EB) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: isActive ? null : Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
      ),
    );
  }
}

class _WorkshopCard extends StatelessWidget {
  final WorkshopModel workshop;
  final VoidCallback onTap;

  const _WorkshopCard({required this.workshop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))],
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFFE5E7EB),
              child: Icon(Icons.store, color: Color(0xFF9CA3AF)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(workshop.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  if (workshop.address != null)
                    Text(workshop.address!, style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 12, color: Color(0xFFF59E0B)),
                      const SizedBox(width: 4),
                      Text(workshop.ratingAverage.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: workshop.isOpen ? const Color(0xFFECFDF3) : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          workshop.isOpen ? 'Open' : 'Closed',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: workshop.isOpen ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }
}

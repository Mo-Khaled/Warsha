import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyWorkshopCubit, MyWorkshopState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: SafeArea(child: _buildBody(context, state)),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MyWorkshopState state) {
    final l10n = S.of(context)!;
    if (state is MyWorkshopLoading) return const LoadingIndicator();
    if (state is MyWorkshopError) {
      return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
    }
    if (state is MyWorkshopNotFound) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.store_outlined, size: 64, color: Color(0xFF9CA3AF)),
            const SizedBox(height: 16),
            Text(l10n.noWorkshopYet, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.push('/workshop/setup'),
              child: Text(l10n.createWorkshop),
            ),
          ],
        ),
      );
    }
    if (state is MyWorkshopLoaded) {
      final w = state.workshop;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              '${l10n.welcomeOwner} ${w.ownerName ?? ''}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.48),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(w.name, style: const TextStyle(fontSize: 16, color: Color(0xFF6B7280))),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: w.isOpen ? const Color(0xFFECFDF3) : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    w.isOpen ? l10n.open : l10n.closed,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: w.isOpen ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: w.isOpen,
                  activeThumbColor: const Color(0xFF2563EB),
                  onChanged: (_) => context.read<MyWorkshopCubit>().toggleOpen(w.id),
                ),
              ],
            ),
            if (w.approvalStatus == 'PENDING') ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, size: 18, color: Color(0xFFB45309)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Your workshop is pending admin approval.',
                        style: TextStyle(fontSize: 14, color: Color(0xFFB45309)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _StatCard(value: w.ratingAverage.toStringAsFixed(1), label: l10n.avgRating)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(value: '${w.reviewCount}', label: l10n.reviews)),
              ],
            ),
            const SizedBox(height: 28),
            _QuickAction(icon: Icons.edit_outlined, label: l10n.editWorkshop, onTap: () => context.push('/workshop/setup')),
            _QuickAction(icon: Icons.access_time, label: l10n.workingHours, onTap: () => context.push('/workshop/working-hours')),
            _QuickAction(icon: Icons.star_outline, label: l10n.reviews, onTap: () => context.push('/workshop/reviews')),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(icon, color: const Color(0xFF2563EB)),
        title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
        onTap: onTap,
      ),
    );
  }
}

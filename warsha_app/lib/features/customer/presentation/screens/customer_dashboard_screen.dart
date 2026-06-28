import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/dashboard/presentation/bloc/customer_dashboard_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final authState = context.watch<AuthBloc>().state;
    final userName = authState is Authenticated ? authState.user.fullName : '';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.goodMorning,
                          style: TextStyle(fontSize: 14, color: const Color(0xFF6B7280)),
                        ),
                        Text(
                          userName,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.48),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/customer/notifications'),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: const Color(0x19000000), blurRadius: 3, offset: const Offset(0, 1))],
                      ),
                      child: const Icon(Icons.notifications_outlined, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              BlocBuilder<CustomerDashboardCubit, CustomerDashboardState>(
                builder: (context, state) {
                  if (state is CustomerDashboardLoading) return const LoadingIndicator();
                  if (state is CustomerDashboardError) {
                    return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                  }
                  if (state is CustomerDashboardLoaded) {
                    final stats = state.stats;
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: _StatCard(
                              icon: Icons.directions_car,
                              iconBg: const Color(0xFFEFF4FF),
                              value: '${stats.vehiclesCount}',
                              label: l10n.myVehicles,
                              onTap: () => context.go('/customer/vehicles'),
                            )),
                            const SizedBox(width: 12),
                            Expanded(child: _StatCard(
                              icon: Icons.calendar_today,
                              iconBg: const Color(0xFFFFFBEB),
                              value: '${stats.upcomingBookings}',
                              label: l10n.upcomingBookings,
                              onTap: () => context.push('/customer/bookings'),
                            )),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _StatCard(
                              icon: Icons.notifications_outlined,
                              iconBg: const Color(0xFFECFDF3),
                              value: '${stats.unreadNotifications}',
                              label: l10n.notifications,
                              onTap: () => context.push('/customer/notifications'),
                            )),
                            const SizedBox(width: 12),
                            Expanded(child: _StatCard(
                              icon: Icons.build_outlined,
                              iconBg: const Color(0xFFFEF2F2),
                              value: '${stats.serviceReminders}',
                              label: l10n.serviceReminders,
                              onTap: () => context.push('/customer/jobs'),
                            )),
                          ],
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 28),
              Text(l10n.quickActions, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _QuickAction(
                icon: Icons.search,
                label: l10n.findAWorkshop,
                subtitle: l10n.searchOrBrowseNearby,
                onTap: () => context.push('/customer/workshops/search'),
              ),
              _QuickAction(
                icon: Icons.add_circle_outline,
                label: l10n.addVehicle,
                subtitle: l10n.registerNewVehicle,
                onTap: () => context.push('/customer/vehicles/add'),
              ),
              _QuickAction(
                icon: Icons.smart_toy_outlined,
                label: l10n.aiAssistant,
                subtitle: l10n.askAboutYourVehicle,
                onTap: () => context.go('/customer/ai'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String value;
  final String label;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.iconBg,
    required this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: const Color(0xFF2563EB)),
            ),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: Color(0xFFEFF4FF), shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: const Color(0xFF2563EB)),
        ),
        title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
        trailing: const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
        onTap: onTap,
      ),
    );
  }
}

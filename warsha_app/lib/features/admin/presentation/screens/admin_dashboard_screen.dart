import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final authState = context.watch<AuthBloc>().state;
    final name = authState is Authenticated ? authState.user.fullName : '';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(l10n.adminPanel, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.48)),
              const SizedBox(height: 6),
              Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 24),
              Text(l10n.needsAttention, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _ActionCard(
                icon: Icons.pending_actions,
                dotColor: const Color(0xFFF59E0B),
                label: l10n.pendingWorkshopApprovals,
                onTap: () => context.push('/admin/approvals'),
              ),
              _ActionCard(
                icon: Icons.update,
                dotColor: const Color(0xFFF59E0B),
                label: l10n.pendingWorkshopUpdates,
                onTap: () => context.push('/admin/updates'),
              ),
              _ActionCard(
                icon: Icons.flag,
                dotColor: const Color(0xFFEF4444),
                label: l10n.reviewsToModerate,
                onTap: () => context.push('/admin/reviews'),
              ),
              const SizedBox(height: 24),
              Text(l10n.management, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _ActionCard(
                icon: Icons.people_outline,
                label: l10n.manageUsers,
                onTap: () => context.go('/admin/users'),
              ),
              _ActionCard(
                icon: Icons.store_outlined,
                label: l10n.manageWorkshops,
                onTap: () => context.go('/admin/workshops'),
              ),
              _ActionCard(
                icon: Icons.tune_outlined,
                label: l10n.lookupsHub,
                onTap: () => context.go('/admin/lookups'),
              ),
              _ActionCard(
                icon: Icons.campaign_outlined,
                label: l10n.broadcastNotification,
                onTap: () => context.push('/admin/notifications'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color? dotColor;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({required this.icon, this.dotColor, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))],
          ),
          child: Row(
            children: [
              if (dotColor != null) ...[
                Container(width: 10, height: 10, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
                const SizedBox(width: 12),
              ] else ...[
                Icon(icon, size: 20, color: const Color(0xFF2563EB)),
                const SizedBox(width: 12),
              ],
              Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
              const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
            ],
          ),
        ),
      ),
    );
  }
}

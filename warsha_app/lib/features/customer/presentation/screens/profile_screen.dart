import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/user/presentation/bloc/user_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        final user = state is UserLoaded ? state.user : null;
        final l10n = S.of(context)!;
        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    'Profile',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.darkCard,
                    backgroundImage: user?.profileImage != null
                        ? NetworkImage(user!.profileImage!)
                        : null,
                    child: user?.profileImage == null
                        ? const Icon(Icons.person, size: 44, color: Color(0xFF6B7280))
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.fullName ?? '',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.edit_outlined,
                        label: 'Edit Profile',
                        onTap: () => context.push('/customer/profile/edit'),
                      ),
                      _MenuItem(
                        icon: Icons.lock_outline,
                        label: 'Change Password',
                        onTap: () => context.push('/customer/profile/change-password'),
                      ),
                      _MenuItem(
                        icon: Icons.notifications_outlined,
                        label: 'Notifications',
                        onTap: () => context.push('/customer/notifications'),
                      ),
                      _MenuItem(
                        icon: Icons.directions_car_outlined,
                        label: 'My Vehicles',
                        onTap: () => context.go('/customer/vehicles'),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.description_outlined,
                        label: l10n.termsAndConditions,
                        onTap: () => context.push('/legal/terms'),
                      ),
                      _MenuItem(
                        icon: Icons.privacy_tip_outlined,
                        label: l10n.privacyPolicy,
                        onTap: () => context.push('/legal/privacy'),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.logout,
                        label: l10n.logout,
                        color: const Color(0xFFEF4444),
                        onTap: () => context.read<AuthBloc>().add(LogoutRequested()),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        children: items
            .map((item) => ListTile(
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: item.color != null
                        ? AppColors.error.withValues(alpha: 0.15)
                        : AppColors.glowBlue.withValues(alpha: 0.13),
                    child: Icon(
                      item.icon,
                      size: 18,
                      color: item.color ?? AppColors.glowBlue,
                    ),
                  ),
                  title: Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: item.color != null ? FontWeight.w600 : FontWeight.w500,
                      color: item.color ?? Colors.white,
                    ),
                  ),
                  trailing: item.color == null
                      ? const Icon(Icons.chevron_right, size: 18, color: Color(0xFF6B7280))
                      : null,
                  onTap: item.onTap,
                ))
            .toList(),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });
}

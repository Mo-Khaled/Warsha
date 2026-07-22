import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_users_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class UsersManagementScreen extends StatelessWidget {
  const UsersManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: context.appColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.appColors.gradientTop,
                    context.appColors.gradientMid,
                    context.appColors.gradientBottom,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 20, bottom: 8),
                    child: Text(
                      l10n.users,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<AdminUsersCubit, AdminUsersState>(
                      builder: (context, state) {
                        if (state is AdminUsersLoading)
                          return LoadingIndicator();
                        if (state is AdminUsersError) {
                          return Center(
                            child: Text(
                              state.message,
                              style: TextStyle(color: context.appColors.error),
                            ),
                          );
                        }
                        if (state is AdminUsersLoaded) {
                          if (state.users.isEmpty) {
                            return const EmptyState(
                              icon: Icons.people_outline,
                              message: 'No users',
                            );
                          }
                          return ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                            itemCount: state.users.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) => _UserTile(
                              user: state.users[index],
                              onToggle: () {
                                final u = state.users[index];
                                if (u.isActive) {
                                  context.read<AdminUsersCubit>().disableUser(
                                    u.id,
                                  );
                                } else {
                                  context.read<AdminUsersCubit>().enableUser(
                                    u.id,
                                  );
                                }
                              },
                            ),
                          );
                        }
                        return SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _roleLabel(S l10n, String role) => switch (role) {
  'WORKSHOP_OWNER' => l10n.workshopOwner,
  'ADMIN' => l10n.admin,
  _ => l10n.customer,
};

class _UserTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onToggle;

  const _UserTile({required this.user, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.appColors.glowBlue.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_rounded,
              size: 20,
              color: context.appColors.glowBlue,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  user.email,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.appColors.textTertiary,
                  ),
                ),
                SizedBox(height: 5),
                Row(
                  children: [
                    _Pill(
                      label: _roleLabel(l10n, user.role),
                      color: context.appColors.glowBlue,
                    ),
                    SizedBox(width: 6),
                    _Pill(
                      label: user.isActive ? l10n.active : l10n.disabled,
                      color: user.isActive
                          ? context.appColors.success
                          : context.appColors.error,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Switch(
            value: user.isActive,
            activeThumbColor: context.appColors.success,
            activeTrackColor: context.appColors.success.withValues(alpha: 0.4),
            inactiveTrackColor: context.appColors.border,
            onChanged: (_) => onToggle(),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

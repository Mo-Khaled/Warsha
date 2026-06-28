import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_users_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class UsersManagementScreen extends StatelessWidget {
  const UsersManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(l10n.users, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: BlocBuilder<AdminUsersCubit, AdminUsersState>(
                builder: (context, state) {
                  if (state is AdminUsersLoading) return const LoadingIndicator();
                  if (state is AdminUsersError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                  if (state is AdminUsersLoaded) {
                    if (state.users.isEmpty) return const EmptyState(icon: Icons.people_outline, message: 'No users');
                    return ListView.separated(
                      padding: const EdgeInsets.all(24),
                      itemCount: state.users.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) => _UserTile(
                        user: state.users[index],
                        onToggle: () {
                          final u = state.users[index];
                          if (u.isActive) {
                            context.read<AdminUsersCubit>().disableUser(u.id);
                          } else {
                            context.read<AdminUsersCubit>().enableUser(u.id);
                          }
                        },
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
    );
  }
}

class _UserTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onToggle;

  const _UserTile({required this.user, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))]),
      child: Row(
        children: [
          CircleAvatar(radius: 20, backgroundColor: const Color(0xFFE5E7EB),
            child: const Icon(Icons.person, size: 20, color: Color(0xFF9CA3AF))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                Text(user.email, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                const SizedBox(height: 4),
                Row(children: [
                  _Pill(label: user.role, color: const Color(0xFF2563EB)),
                  const SizedBox(width: 6),
                  _Pill(label: user.isActive ? S.of(context)!.active : S.of(context)!.disabled,
                    color: user.isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444)),
                ]),
              ],
            ),
          ),
          Switch(value: user.isActive, activeThumbColor: const Color(0xFF22C55E), onChanged: (_) => onToggle()),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/user/presentation/bloc/user_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeScale;
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _fadeScale = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        final user = state is UserLoaded ? state.user : null;

        return Scaffold(
          backgroundColor: AppColors.darkBg,
          body: Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.gradientTop,
                        AppColors.gradientMid,
                        AppColors.gradientBottom,
                      ],
                    ),
                  ),
                ),
              ),
              const Positioned.fill(
                child: CustomPaint(painter: _DotGridPainter()),
              ),
              SafeArea(
                bottom: false,
                child: Builder(
                  builder: (context) {
                    final bottomInset = MediaQuery.paddingOf(context).bottom;
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        20, 24, 20, bottomInset + 100,
                      ),
                      child: FadeTransition(
                        opacity: _fadeScale,
                        child: SlideTransition(
                          position: _slideUp,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text(
                                'Profile',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 32),
                              _AvatarHero(user: user),
                              const SizedBox(height: 32),
                              _ProfileSection(
                                label: 'Account',
                                items: [
                                  _ProfileItem(
                                    icon: Icons.edit_rounded,
                                    label: 'Edit Profile',
                                    onTap: () =>
                                        context.push('/customer/profile/edit'),
                                  ),
                                  _ProfileItem(
                                    icon: Icons.lock_rounded,
                                    label: 'Change Password',
                                    onTap: () => context.push(
                                      '/customer/profile/change-password',
                                    ),
                                  ),
                                  _ProfileItem(
                                    icon: Icons.notifications_rounded,
                                    label: 'Notifications',
                                    onTap: () =>
                                        context.push('/customer/notifications'),
                                  ),
                                  _ProfileItem(
                                    icon: Icons.directions_car_rounded,
                                    label: 'My Vehicles',
                                    onTap: () =>
                                        context.go('/customer/vehicles'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _ProfileSection(
                                label: 'Legal',
                                items: [
                                  _ProfileItem(
                                    icon: Icons.description_rounded,
                                    label: l10n.termsAndConditions,
                                    onTap: () =>
                                        context.push('/legal/terms'),
                                  ),
                                  _ProfileItem(
                                    icon: Icons.privacy_tip_rounded,
                                    label: l10n.privacyPolicy,
                                    onTap: () =>
                                        context.push('/legal/privacy'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              GlassCard(
                                padding: EdgeInsets.zero,
                                child: _ProfileTile(
                                  icon: Icons.logout_rounded,
                                  iconColor: AppColors.error,
                                  label: l10n.logout,
                                  textColor: AppColors.error,
                                  showChevron: false,
                                  onTap: () => _confirmLogout(context, l10n),
                                ),
                              ),
                              const SizedBox(height: 32),
                              Text(
                                'Warsha v1.0.0',
                                style: const TextStyle(
                                  color: Color(0xFF4B5563),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmLogout(BuildContext context, S l10n) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Sign Out',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Are you sure you want to sign out of your account?',
          style: TextStyle(color: Color(0xFF9CA3AF), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(LogoutRequested());
            },
            child: Text(
              l10n.logout,
              style: const TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Avatar hero section ──────────────────────────────────────────────────────

class _AvatarHero extends StatelessWidget {
  final UserModel? user;
  const _AvatarHero({required this.user});

  @override
  Widget build(BuildContext context) {
    final initials = _initials(user?.fullName ?? 'W');

    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.glowBlue, Color(0xFF1E40AF)],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.glowBlue.withValues(alpha: 0.4),
                blurRadius: 28,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: user?.profileImage != null
              ? ClipOval(
                  child: Image.network(
                    user!.profileImage!,
                    fit: BoxFit.cover,
                  ),
                )
              : Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 14),
        Text(
          user?.fullName ?? '',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          user?.email ?? '',
          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
        ),
        if (user?.phone != null) ...[
          const SizedBox(height: 2),
          Text(
            user!.phone!,
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
          ),
        ],
      ],
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'W';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}

// ── Section with label ───────────────────────────────────────────────────────

class _ProfileSection extends StatelessWidget {
  final String label;
  final List<_ProfileItem> items;

  const _ProfileSection({required this.label, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                _ProfileTile(
                  icon: items[i].icon,
                  label: items[i].label,
                  onTap: items[i].onTap,
                ),
                if (i < items.length - 1)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.darkBorder.withValues(alpha: 0.5),
                    indent: 56,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

// ── Individual tile ──────────────────────────────────────────────────────────

class _ProfileTile extends StatefulWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final Color? textColor;
  final bool showChevron;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon,
    this.iconColor,
    required this.label,
    this.textColor,
    this.showChevron = true,
    required this.onTap,
  });

  @override
  State<_ProfileTile> createState() => _ProfileTileState();
}

class _ProfileTileState extends State<_ProfileTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.iconColor ?? AppColors.glowBlue;
    final textColor = widget.textColor ?? Colors.white;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedOpacity(
        opacity: _pressed ? 0.65 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(widget.icon, color: accent, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (widget.showChevron)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF4B5563),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Background painter ───────────────────────────────────────────────────────

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.03);
    const spacing = 24.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

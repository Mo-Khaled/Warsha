import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/app.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/haptics.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/subscription/presentation/bloc/subscription_cubit.dart';
import 'package:warsha_app/features/user/presentation/bloc/user_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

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
      duration: Duration(milliseconds: 500),
    )..forward();
    _fadeScale = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween(
      begin: Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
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
                child: CustomPaint(
                  painter: _DotGridPainter(context.appColors.gridDot),
                ),
              ),
              Positioned.fill(
                child: SafeArea(
                  bottom: false,
                  child: Builder(
                    builder: (context) {
                      final bottomInset = MediaQuery.paddingOf(context).bottom;
                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          24,
                          20,
                          bottomInset + 100,
                        ),
                        child: FadeTransition(
                          opacity: _fadeScale,
                          child: SlideTransition(
                            position: _slideUp,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Profile',
                                  style: TextStyle(
                                    color: context.appColors.textPrimary,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 32),
                                _AvatarHero(user: user),
                                SizedBox(height: 24),
                                if (user?.role == 'CUSTOMER') ...[
                                  const _GarageSummaryCard(),
                                  SizedBox(height: 20),
                                ],
                                if (user != null) ...[
                                  _GoProBanner(role: user.role),
                                  SizedBox(height: 20),
                                ],
                                _ProfileSection(
                                  label: 'Account',
                                  accentColor: context.appColors.glowBlue,
                                  items: [
                                    _ProfileItem(
                                      icon: Icons.edit_rounded,
                                      label: 'Edit Profile',
                                      onTap: () => context.push(
                                        '/customer/profile/edit',
                                      ),
                                    ),
                                    _ProfileItem(
                                      icon: Icons.lock_rounded,
                                      label: 'Change Password',
                                      onTap: () => context.push(
                                        '/customer/profile/change-password',
                                      ),
                                    ),
                                    _ProfileItem(
                                      icon: Icons.delete_forever_rounded,
                                      label: 'Delete Account',
                                      onTap: () => context.push(
                                        '/customer/profile/delete-account',
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20),
                                _ProfileSection(
                                  label: 'Billing',
                                  accentColor: context.appColors.glowBlue,
                                  items: [
                                    _ProfileItem(
                                      icon: Icons.workspace_premium_outlined,
                                      label: 'My Subscription',
                                      onTap: () =>
                                          context.push('/subscription/my'),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20),
                                _ProfileSection(
                                  label: 'Notifications',
                                  accentColor: context.appColors.warning,
                                  items: [
                                    _ProfileItem(
                                      icon: Icons.notifications_rounded,
                                      label: 'Notifications',
                                      onTap: () => context.push(
                                        '/customer/notifications',
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20),
                                _ProfileSection(
                                  label: 'Preferences',
                                  accentColor: context.appColors.glowBlue,
                                  items: [
                                    _ProfileItem(
                                      icon: Icons.language_rounded,
                                      label: l10n.language,
                                      onTap: () =>
                                          _showLanguagePicker(context, l10n),
                                    ),
                                    _ProfileItem(
                                      icon: Icons.brightness_6_rounded,
                                      label: l10n.theme,
                                      subtitle: _themeModeLabel(
                                        l10n,
                                        WarshaThemeScope.of(context).themeMode,
                                      ),
                                      onTap: () =>
                                          _showThemePicker(context, l10n),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20),
                                _ProfileSection(
                                  label: 'Support',
                                  accentColor: context.appColors.glowBlue,
                                  items: [
                                    _ProfileItem(
                                      icon: Icons.support_agent_rounded,
                                      label: 'Contact Us',
                                      onTap: () =>
                                          context.push('/support/contact'),
                                    ),
                                    _ProfileItem(
                                      icon: Icons.confirmation_number_rounded,
                                      label: 'My Tickets',
                                      onTap: () =>
                                          context.push('/support/tickets'),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20),
                                _ProfileSection(
                                  label: 'Legal',
                                  accentColor: context.appColors.textMuted,
                                  items: [
                                    _ProfileItem(
                                      icon: Icons.description_rounded,
                                      label: l10n.termsAndConditions,
                                      onTap: () => context.push('/legal/terms'),
                                    ),
                                    _ProfileItem(
                                      icon: Icons.privacy_tip_rounded,
                                      label: l10n.privacyPolicy,
                                      onTap: () =>
                                          context.push('/legal/privacy'),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20),
                                GlassCard(
                                  padding: EdgeInsets.zero,
                                  child: _ProfileTile(
                                    icon: Icons.logout_rounded,
                                    iconColor: context.appColors.error,
                                    label: l10n.logout,
                                    textColor: context.appColors.error,
                                    showChevron: false,
                                    onTap: () => _confirmLogout(context, l10n),
                                  ),
                                ),
                                SizedBox(height: 32),
                                Text(
                                  'Warsha v1.0.0',
                                  style: TextStyle(
                                    color: context.appColors.textDisabled,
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
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLanguagePicker(BuildContext context, S l10n) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.selectLanguage,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 12),
              ListTile(
                leading: Text('🇬🇧', style: TextStyle(fontSize: 22)),
                title: Text(
                  l10n.english,
                  style: TextStyle(color: context.appColors.textPrimary),
                ),
                onTap: () => _selectLanguage(sheetContext, 'en'),
              ),
              ListTile(
                leading: Text('🇪🇬', style: TextStyle(fontSize: 22)),
                title: Text(
                  l10n.arabic,
                  style: TextStyle(color: context.appColors.textPrimary),
                ),
                onTap: () => _selectLanguage(sheetContext, 'ar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectLanguage(BuildContext sheetContext, String code) async {
    final prefs = sl<SharedPreferences>();
    await prefs.setString(AppConstants.localeKey, code);
    await prefs.setBool(AppConstants.languageSelectedKey, true);
    if (!sheetContext.mounted) return;
    WarshaLocaleScope.of(sheetContext).setLocale(Locale(code));
    Navigator.pop(sheetContext);
  }

  void _showThemePicker(BuildContext context, S l10n) {
    final selectedThemeMode = WarshaThemeScope.of(context).themeMode;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.selectTheme,
                style: TextStyle(
                  color: sheetContext.appColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8),
              ...ThemeMode.values.map(
                (themeMode) => RadioListTile<ThemeMode>(
                  value: themeMode,
                  groupValue: selectedThemeMode,
                  activeColor: sheetContext.appColors.primary,
                  title: Text(
                    _themeModeLabel(l10n, themeMode),
                    style: TextStyle(color: sheetContext.appColors.textPrimary),
                  ),
                  onChanged: (value) {
                    if (value != null) _selectThemeMode(sheetContext, value);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectThemeMode(
    BuildContext sheetContext,
    ThemeMode themeMode,
  ) async {
    await WarshaThemeScope.of(sheetContext).setThemeMode(themeMode);
    if (sheetContext.mounted) Navigator.pop(sheetContext);
  }

  String _themeModeLabel(S l10n, ThemeMode themeMode) => switch (themeMode) {
    ThemeMode.light => l10n.lightTheme,
    ThemeMode.dark => l10n.darkTheme,
    ThemeMode.system => l10n.systemTheme,
  };

  void _confirmLogout(BuildContext context, S l10n) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Sign Out',
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out of your account?',
          style: TextStyle(color: context.appColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: context.appColors.textPrimary,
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
              style: TextStyle(
                color: context.appColors.error,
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

class _AvatarHero extends StatefulWidget {
  final UserModel? user;
  const _AvatarHero({required this.user});

  @override
  State<_AvatarHero> createState() => _AvatarHeroState();
}

class _AvatarHeroState extends State<_AvatarHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scale;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 320),
    );
    _scale = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.94), weight: 40),
        TweenSequenceItem(tween: Tween(begin: 0.94, end: 1.0), weight: 60),
      ],
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeOut));
    _glow = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.4, end: 0.85), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 0.4), weight: 60),
    ]).animate(_pulseController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _initials(widget.user?.fullName ?? 'W');

    return Column(
      children: [
        GestureDetector(
          onTap: () {
            Haptics.light();
            _pulseController.forward(from: 0);
          },
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) => Transform.scale(
              scale: _scale.value,
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [context.appColors.glowBlue, Color(0xFF1E40AF)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: context.appColors.glowBlue.withValues(
                        alpha: _glow.value,
                      ),
                      blurRadius: 28,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: widget.user?.profileImage != null
                    ? ClipOval(
                        child: Image.network(
                          widget.user!.profileImage!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Center(
                        child: Text(
                          initials,
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
        SizedBox(height: 14),
        Text(
          widget.user?.fullName ?? '',
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 4),
        Text(
          widget.user?.email ?? '',
          style: TextStyle(color: context.appColors.textMuted, fontSize: 14),
        ),
        if (widget.user?.phone != null) ...[
          SizedBox(height: 2),
          Text(
            widget.user!.phone!,
            style: TextStyle(
              color: context.appColors.textTertiary,
              fontSize: 13,
            ),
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

// ── Garage summary card ──────────────────────────────────────────────────────

class _GarageSummaryCard extends StatelessWidget {
  const _GarageSummaryCard();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<VehicleListCubit>(
      create: (_) => sl<VehicleListCubit>()..loadVehicles(),
      child: Builder(
        builder: (context) {
          final state = context.watch<VehicleListCubit>().state;
          final count = state is VehicleListLoaded ? state.vehicles.length : 0;

          return GlassCard(
            onTap: () => context.go('/customer/vehicles'),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.appColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.garage_rounded,
                    color: context.appColors.secondary,
                    size: 20,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Garage',
                        style: TextStyle(
                          color: context.appColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        count == 0
                            ? 'No vehicles yet'
                            : '$count vehicle${count == 1 ? '' : 's'}',
                        style: TextStyle(
                          color: context.appColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: context.appColors.textTertiary,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Section with label ───────────────────────────────────────────────────────

/// Shown above the Account section for Free-tier users only — a paywall
/// entry point matching the reference app's "Go Pro" banner. Hidden once
/// the user has an active subscription, or if the subscription state
/// hasn't resolved yet (avoids a layout flash before the first load).
class _GoProBanner extends StatelessWidget {
  final String role;
  const _GoProBanner({required this.role});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SubscriptionCubit>(
      create: (_) => sl<SubscriptionCubit>()..loadAll(role),
      child: Builder(
        builder: (context) {
          final state = context.watch<SubscriptionCubit>().state;
          if (state is! SubscriptionLoaded ||
              state.mySubscription.hasActiveSubscription) {
            return SizedBox.shrink();
          }

          return PressScale(
            onTap: () => context.push('/subscription/plans'),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [context.appColors.glowBlue, Color(0xFF1E1B4B)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Go Pro',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Unlock unlimited access to everything',
                          style: TextStyle(
                            color: Color(0xFFDBEAFE),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String label;
  final Color accentColor;
  final List<_ProfileItem> items;

  const _ProfileSection({
    required this.label,
    required this.accentColor,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            label.toUpperCase(),
            style: TextStyle(
              color: context.appColors.textTertiary,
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
                  iconColor: accentColor,
                  label: items[i].label,
                  subtitle: items[i].subtitle,
                  onTap: items[i].onTap,
                ),
                if (i < items.length - 1)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.appColors.border.withValues(alpha: 0.5),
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
  final String? subtitle;
  final VoidCallback onTap;

  const _ProfileItem({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.onTap,
  });
}

// ── Individual tile ──────────────────────────────────────────────────────────

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String? subtitle;
  final Color? textColor;
  final bool showChevron;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon,
    this.iconColor,
    required this.label,
    this.subtitle,
    this.textColor,
    this.showChevron = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = iconColor ?? context.appColors.glowBlue;
    final tileTextColor = textColor ?? context.appColors.textPrimary;

    return PressScale(
      onTap: onTap,
      scaleTo: 0.98,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accent, size: 18),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: tileTextColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: context.appColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                color: context.appColors.textDisabled,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

// ── Background painter ───────────────────────────────────────────────────────

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 24.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      color != oldDelegate.color;
}

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/app.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/core/localization/display_name.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/haptics.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/duotone_icon_badge.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/go_pro_banner.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/page_back_button.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/user/presentation/bloc/user_cubit.dart';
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
  late final StreamSubscription<RefreshDomain> _refreshSubscription;
  // The reveal animation only makes sense once the real, role-shaped content
  // is ready — starting it in initState (before UserCubit has loaded) played
  // it over an empty skeleton, then the actual content popped in unanimated
  // once data arrived, reading as a flash-then-jump. Firing it once here
  // instead, the first time loaded content exists, fixes that.
  bool _hasAnimatedIn = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _fadeScale = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween(
      begin: Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _refreshSubscription = sl<DomainRefreshNotifier>().changes
        .where((domain) => domain == RefreshDomain.profile)
        .listen((_) {
          if (mounted) context.read<UserCubit>().loadUser();
        });
  }

  @override
  void dispose() {
    _refreshSubscription.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return BlocConsumer<UserCubit, UserState>(
      listener: (context, state) {
        if (state is UserLoaded) {
          context.read<AuthBloc>().add(AuthUserRefreshed(state.user));
        }
      },
      builder: (context, state) {
        if (state is UserLoaded && !_hasAnimatedIn) {
          _hasAnimatedIn = true;
          _controller.forward();
        }
        final user = state is UserLoaded ? state.user : null;
        final isCustomer = user?.role == 'CUSTOMER';
        final isWorkshopOwner = user?.role == 'WORKSHOP_OWNER';
        // Workshop owners now get the same slim Account-only profile as
        // customers, with the rest (Billing/Notifications/Preferences/
        // Support/Legal/Logout) living in WorkshopSettingsScreen. Admins
        // still see the full inline page below since they have no separate
        // Settings entry point yet.
        final showInlineSettings = !isCustomer && !isWorkshopOwner;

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
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _DotGridPainter(context.appColors.gridDot),
                  ),
                ),
              ),
              Positioned.fill(
                child: SafeArea(
                  bottom: false,
                  child: Builder(
                    builder: (context) {
                      final bottomInset = MediaQuery.paddingOf(context).bottom;
                      return TirePullToRefresh(
                        onRefresh: () => context.read<UserCubit>().loadUser(),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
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
                                  Row(
                                    children: [
                                      PageBackButton(),
                                      Expanded(
                                        child: Text(
                                          isCustomer
                                              ? l10n.accountLabel
                                              : l10n.profile,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color:
                                                context.appColors.textPrimary,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 48),
                                    ],
                                  ),
                                  SizedBox(height: 32),
                                  if (!isCustomer && user != null) ...[
                                    GoProBanner(role: user.role),
                                    SizedBox(height: 20),
                                  ],
                                  _AvatarHero(user: user),
                                  SizedBox(height: 24),
                                  _ProfileSection(
                                    label: l10n.accountLabel,
                                    accentColor: context.appColors.glowBlue,
                                    items: [
                                      if (isWorkshopOwner)
                                        _ProfileItem(
                                          icon: Icons.settings_outlined,
                                          label: l10n.settings,
                                          onTap: () => context.push(
                                            '/workshop/settings',
                                          ),
                                        ),
                                      _ProfileItem(
                                        icon: Icons.edit_rounded,
                                        label: l10n.editProfile,
                                        onTap: () => context.push(
                                          '/customer/profile/edit',
                                        ),
                                      ),
                                      _ProfileItem(
                                        icon: Icons.lock_rounded,
                                        label: l10n.changePassword,
                                        onTap: () => context.push(
                                          '/customer/profile/change-password',
                                        ),
                                      ),
                                      _ProfileItem(
                                        icon: Icons.delete_forever_rounded,
                                        label: l10n.deleteAccount,
                                        iconColor: context.appColors.error,
                                        onTap: () => context.push(
                                          '/customer/profile/delete-account',
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Billing/Notifications/Preferences/Support/
                                  // Legal/Logout live in a separate Settings
                                  // screen for customers and workshop owners;
                                  // admin still sees the full profile page
                                  // since it has no separate Settings entry
                                  // point yet.
                                  if (showInlineSettings) ...[
                                    SizedBox(height: 20),
                                    _ProfileSection(
                                      label: l10n.billingLabel,
                                      accentColor: context.appColors.purple,
                                      items: [
                                        _ProfileItem(
                                          icon:
                                              Icons.workspace_premium_outlined,
                                          label: l10n.mySubscription,
                                          onTap: () =>
                                              context.push('/subscription/my'),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 20),
                                    _ProfileSection(
                                      label: l10n.notifications,
                                      accentColor: context.appColors.warning,
                                      items: [
                                        _ProfileItem(
                                          icon: Icons.notifications_rounded,
                                          label: l10n.notifications,
                                          onTap: () => context.push(
                                            '/customer/notifications',
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 20),
                                    _ProfileSection(
                                      label: l10n.preferencesLabel,
                                      accentColor: context.appColors.secondary,
                                      items: [
                                        _ProfileItem(
                                          icon: Icons.language_rounded,
                                          label: l10n.language,
                                          onTap: () => _showLanguagePicker(
                                            context,
                                            l10n,
                                          ),
                                        ),
                                        _ProfileItem(
                                          icon: Icons.brightness_6_rounded,
                                          label: l10n.theme,
                                          subtitle: _themeModeLabel(
                                            l10n,
                                            WarshaThemeScope.of(
                                              context,
                                            ).themeMode,
                                          ),
                                          onTap: () =>
                                              _showThemePicker(context, l10n),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 20),
                                    _ProfileSection(
                                      label: l10n.supportLabel,
                                      accentColor: context.appColors.success,
                                      items: [
                                        _ProfileItem(
                                          icon: Icons.support_agent_rounded,
                                          label: l10n.contactUs,
                                          onTap: () =>
                                              context.push('/support/contact'),
                                        ),
                                        _ProfileItem(
                                          icon:
                                              Icons.confirmation_number_rounded,
                                          label: l10n.myTickets,
                                          onTap: () =>
                                              context.push('/support/tickets'),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 20),
                                    _ProfileSection(
                                      label: l10n.legalLabel,
                                      accentColor: context.appColors.textMuted,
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
                                    SizedBox(height: 20),
                                    GlassCard(
                                      padding: EdgeInsets.zero,
                                      child: _ProfileTile(
                                        icon: Icons.logout_rounded,
                                        iconColor: context.appColors.error,
                                        label: l10n.logout,
                                        textColor: context.appColors.error,
                                        showChevron: false,
                                        onTap: () =>
                                            _confirmLogout(context, l10n),
                                      ),
                                    ),
                                    SizedBox(height: 32),
                                    Text(
                                      l10n.appVersionLabel,
                                      style: TextStyle(
                                        color: context.appColors.textDisabled,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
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
          l10n.signOutTitle,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.signOutConfirm,
          style: TextStyle(color: context.appColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n.cancel,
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
    final name = widget.user == null
        ? null
        : displayName(context, widget.user!.fullName, widget.user!.nameAr);
    final initials = _initials(name ?? 'W');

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
                        child: CachedNetworkImage(
                          imageUrl: widget.user!.profileImage!,
                          fit: BoxFit.cover,
                          fadeInDuration: const Duration(milliseconds: 200),
                        ),
                      )
                    : Center(
                        child: Text(
                          initials,
                          style: TextStyle(
                            color: Colors.white,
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
          name ?? '',
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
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
                  iconColor: items[i].iconColor ?? accentColor,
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
  final Color? iconColor;
  final VoidCallback onTap;

  const _ProfileItem({
    required this.icon,
    required this.label,
    this.subtitle,
    this.iconColor,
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
            DuotoneIconBadge(icon: icon, color: accent, size: 36),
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/app.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/localization/display_name.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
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
import 'package:app_settings/app_settings.dart';

/// Workshop-owner counterpart of the customer [SettingsScreen]
/// (`features/customer/presentation/screens/settings_screen.dart`) — same
/// section layout, minus the "My Jobs" shortcut (workshop owners already
/// have a dedicated Jobs tab in their bottom nav).
class WorkshopSettingsScreen extends StatelessWidget {
  const WorkshopSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return BlocProvider<UserCubit>(
      create: (_) => sl<UserCubit>()..loadUser(),
      child: Scaffold(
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
                child: Builder(
                  builder: (context) {
                    final bottomInset = MediaQuery.paddingOf(context).bottom;
                    return TirePullToRefresh(
                      onRefresh: () => context.read<UserCubit>().loadUser(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          20,
                          12,
                          20,
                          bottomInset + 100,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                PageBackButton(),
                                SizedBox(width: 4),
                                Text(
                                  l10n.settings,
                                  style: TextStyle(
                                    color: context.appColors.textPrimary,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            BlocBuilder<UserCubit, UserState>(
                              builder: (context, state) {
                                final user = state is UserLoaded
                                    ? state.user
                                    : null;
                                return GoProBanner(
                                  role: user?.role ?? 'WORKSHOP_OWNER',
                                );
                              },
                            ),
                            SizedBox(height: 20),
                            _SectionLabel(label: l10n.settingsAccount),
                            SizedBox(height: 8),
                            const _AccountRow(),
                            SizedBox(height: 12),
                            GlassCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  _SettingsTile(
                                    icon: Icons.edit_rounded,
                                    color: context.appColors.glowBlue,
                                    label: l10n.editProfile,
                                    onTap: () =>
                                        context.push('/customer/profile/edit'),
                                  ),
                                  _divider(context),
                                  _SettingsTile(
                                    icon: Icons.lock_rounded,
                                    color: context.appColors.glowBlue,
                                    label: l10n.changePassword,
                                    onTap: () => context.push(
                                      '/customer/profile/change-password',
                                    ),
                                  ),
                                  _divider(context),
                                  _SettingsTile(
                                    icon: Icons.delete_forever_rounded,
                                    color: context.appColors.error,
                                    label: l10n.deleteAccount,
                                    onTap: () => context.push(
                                      '/customer/profile/delete-account',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20),
                            _SectionLabel(label: l10n.settingsServices),
                            SizedBox(height: 8),
                            GlassCard(
                              padding: EdgeInsets.zero,
                              child: _SettingsTile(
                                icon: Icons.workspace_premium_rounded,
                                color: context.appColors.purple,
                                label: l10n.mySubscription,
                                onTap: () => context.push('/subscription/my'),
                              ),
                            ),
                            SizedBox(height: 20),
                            _SectionLabel(label: l10n.settingsPreferences),
                            SizedBox(height: 8),
                            GlassCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  _SettingsTile(
                                    icon: Icons.notifications_rounded,
                                    color: context.appColors.glowBlue,
                                    label: l10n.notifications,
                                    subtitle: l10n.manageInSystemSettings,
                                    onTap: () => AppSettings.openAppSettings(
                                      type: AppSettingsType.notification,
                                    ),
                                  ),
                                  _divider(context),
                                  _SettingsTile(
                                    icon: Icons.language_rounded,
                                    color: context.appColors.amber,
                                    label: l10n.language,
                                    onTap: () =>
                                        _showLanguagePicker(context, l10n),
                                  ),
                                  _divider(context),
                                  _SettingsTile(
                                    icon: Icons.brightness_6_rounded,
                                    color: context.appColors.secondary,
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
                            ),
                            SizedBox(height: 20),
                            _SectionLabel(label: l10n.settingsSupport),
                            SizedBox(height: 8),
                            GlassCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  _SettingsTile(
                                    icon: Icons.support_agent_rounded,
                                    color: context.appColors.success,
                                    label: l10n.contactUs,
                                    onTap: () =>
                                        context.push('/support/contact'),
                                  ),
                                  _divider(context),
                                  _SettingsTile(
                                    icon: Icons.confirmation_number_rounded,
                                    color: context.appColors.glowBlue,
                                    label: l10n.myTickets,
                                    onTap: () =>
                                        context.push('/support/tickets'),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20),
                            _SectionLabel(label: l10n.settingsLegal),
                            SizedBox(height: 8),
                            GlassCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  _SettingsTile(
                                    icon: Icons.description_rounded,
                                    color: context.appColors.textMuted,
                                    label: l10n.termsAndConditions,
                                    onTap: () => context.push('/legal/terms'),
                                  ),
                                  _divider(context),
                                  _SettingsTile(
                                    icon: Icons.privacy_tip_rounded,
                                    color: context.appColors.textMuted,
                                    label: l10n.privacyPolicy,
                                    onTap: () => context.push('/legal/privacy'),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20),
                            GlassCard(
                              padding: EdgeInsets.zero,
                              child: _SettingsTile(
                                icon: Icons.logout_rounded,
                                color: context.appColors.error,
                                label: l10n.logout,
                                textColor: context.appColors.error,
                                showChevron: false,
                                onTap: () => _confirmLogout(context, l10n),
                              ),
                            ),
                            SizedBox(height: 32),
                            Center(
                              child: Text(
                                'Warsha v1.0.0',
                                style: TextStyle(
                                  color: context.appColors.textDisabled,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    color: context.appColors.border.withValues(alpha: 0.5),
    indent: 68,
  );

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
                leading: _LanguageCodeBadge(code: 'US'),
                title: Text(
                  l10n.english,
                  style: TextStyle(color: context.appColors.textPrimary),
                ),
                onTap: () => _selectLanguage(sheetContext, 'en'),
              ),
              ListTile(
                leading: _LanguageCodeBadge(code: 'AR'),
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
          l10n.signOut,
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

class _AccountRow extends StatelessWidget {
  const _AccountRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        final user = state is UserLoaded ? state.user : null;
        return GlassCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              DuotoneIconBadge(
                icon: Icons.person_rounded,
                color: context.appColors.glowBlue,
                size: 40,
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user == null
                          ? S.of(context)!.account
                          : displayName(context, user.fullName, user.nameAr),
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (user?.email != null) ...[
                      SizedBox(height: 2),
                      Text(
                        user!.email,
                        style: TextStyle(
                          color: context.appColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label.toUpperCase(),
    style: TextStyle(
      color: context.appColors.textTertiary,
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.1,
    ),
  );
}

class _LanguageCodeBadge extends StatelessWidget {
  const _LanguageCodeBadge({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 24,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.appColors.cardHighlight,
      borderRadius: BorderRadius.circular(7),
      border: Border.all(color: context.appColors.border),
    ),
    child: Text(
      code,
      style: TextStyle(
        color: context.appColors.textPrimary,
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String? subtitle;
  final Color? textColor;
  final bool showChevron;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.color,
    required this.label,
    this.subtitle,
    this.textColor,
    this.showChevron = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.98,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            DuotoneIconBadge(icon: icon, color: color, size: 40),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: textColor ?? context.appColors.textPrimary,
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

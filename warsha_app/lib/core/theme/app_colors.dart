import 'package:flutter/material.dart';

/// Semantic colors used by Warsha's custom UI beyond Material's ColorScheme.
///
/// Access these values from a widget with `context.appColors` so they react to
/// the active light or dark theme.
@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.secondary,
    required this.secondaryLight,
    required this.background,
    required this.surface,
    required this.card,
    required this.cardHighlight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textMuted,
    required this.textDisabled,
    required this.divider,
    required this.border,
    required this.glowBlue,
    required this.glowBlueDim,
    required this.gradientTop,
    required this.gradientMid,
    required this.gradientBottom,
    required this.gridDot,
    required this.shadow,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.amber,
    required this.purple,
    required this.pendingAmber,
    required this.pendingBackground,
    required this.statusPending,
    required this.statusConfirmed,
    required this.statusCancelled,
    required this.statusRejected,
    required this.statusCompleted,
    required this.statusInProgress,
    required this.statusWaiting,
  });

  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color secondary;
  final Color secondaryLight;
  final Color background;
  final Color surface;
  final Color card;
  final Color cardHighlight;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textMuted;
  final Color textDisabled;
  final Color divider;
  final Color border;
  final Color glowBlue;
  final Color glowBlueDim;
  final Color gradientTop;
  final Color gradientMid;
  final Color gradientBottom;
  final Color gridDot;
  final Color shadow;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color amber;
  final Color purple;
  final Color pendingAmber;
  final Color pendingBackground;
  final Color statusPending;
  final Color statusConfirmed;
  final Color statusCancelled;
  final Color statusRejected;
  final Color statusCompleted;
  final Color statusInProgress;
  final Color statusWaiting;

  // Primary hue is a deep teal-petrol rather than a default SaaS blue —
  // reads as automotive/instrument-panel. `secondary` is a vibrant pink,
  // chosen (via ui-ux-pro-max) to replace an earlier orange that read as
  // too "traffic cone" — pink pairs cleanly with teal without colliding
  // with the existing amber/purple/success/error tokens. Used as the
  // workshop-owner screens' accent (see call sites of `context.appColors.secondary`).
  static const light = AppColorTokens(
    primary: Color(0xFF0E7C7B),
    primaryLight: Color(0xFF14B8AA),
    primaryDark: Color(0xFF0B5E5D),
    secondary: Color(0xFFEC4899),
    secondaryLight: Color(0xFFF472B6),
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    cardHighlight: Color(0xFFF1F5F9),
    textPrimary: Color(0xFF1E293B),
    textSecondary: Color(0xFF475569),
    textTertiary: Color(0xFF64748B),
    textMuted: Color(0xFF64748B),
    textDisabled: Color(0xFF94A3B8),
    divider: Color(0xFFE2E8F0),
    border: Color(0xFFCBD5E1),
    glowBlue: Color(0xFF10A399),
    glowBlueDim: Color(0x4010A399),
    gradientTop: Color(0xFFF8FAFC),
    gradientMid: Color(0xFFF1F5F9),
    gradientBottom: Color(0xFFEEFBF9),
    gridDot: Color(0x1410A399),
    shadow: Color(0x1A0F172A),
    success: Color(0xFF16A34A),
    warning: Color(0xFFCA8A04),
    error: Color(0xFFDC2626),
    info: Color(0xFF10A399),
    amber: Color(0xFFD97706),
    purple: Color(0xFF7C3AED),
    pendingAmber: Color(0xFFD97706),
    pendingBackground: Color(0xFFB45309),
    statusPending: Color(0xFFD97706),
    statusConfirmed: Color(0xFF16A34A),
    statusCancelled: Color(0xFFDC2626),
    statusRejected: Color(0xFFDC2626),
    statusCompleted: Color(0xFF10A399),
    statusInProgress: Color(0xFF0E7C7B),
    statusWaiting: Color(0xFFD97706),
  );

  static const dark = AppColorTokens(
    primary: Color(0xFF14B8AA),
    primaryLight: Color(0xFF5EEAD4),
    primaryDark: Color(0xFF0F766E),
    secondary: Color(0xFFEC4899),
    secondaryLight: Color(0xFFF472B6),
    background: Color(0xFF0D1117),
    surface: Color(0xFF161B22),
    card: Color(0xFF1C2333),
    cardHighlight: Color(0xFF2D3748),
    textPrimary: Colors.white,
    textSecondary: Color(0xFFD1D5DB),
    textTertiary: Color(0xFF9CA3AF),
    textMuted: Color(0xFF9CA3AF),
    textDisabled: Color(0xFF4B5563),
    divider: Color(0xFF30363D),
    border: Color(0xFF30363D),
    glowBlue: Color(0xFF2DD4BF),
    glowBlueDim: Color(0x402DD4BF),
    gradientTop: Color(0xFF0D1117),
    gradientMid: Color(0xFF111827),
    gradientBottom: Color(0xFF0A1615),
    gridDot: Color(0x08FFFFFF),
    shadow: Color(0x66000000),
    success: Color(0xFF22C55E),
    warning: Color(0xFFEAB308),
    error: Color(0xFFEF4444),
    info: Color(0xFF5EEAD4),
    amber: Color(0xFFF59E0B),
    purple: Color(0xFF8B5CF6),
    pendingAmber: Color(0xFFFBBF24),
    pendingBackground: Color(0xFFB45309),
    statusPending: Color(0xFFFBBF24),
    statusConfirmed: Color(0xFF22C55E),
    statusCancelled: Color(0xFFEF4444),
    statusRejected: Color(0xFFEF4444),
    statusCompleted: Color(0xFF5EEAD4),
    statusInProgress: Color(0xFF14B8AA),
    statusWaiting: Color(0xFFFBBF24),
  );

  @override
  AppColorTokens copyWith() => this;

  @override
  AppColorTokens lerp(covariant ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColorTokens(
      primary: mix(primary, other.primary), primaryLight: mix(primaryLight, other.primaryLight), primaryDark: mix(primaryDark, other.primaryDark), secondary: mix(secondary, other.secondary), secondaryLight: mix(secondaryLight, other.secondaryLight), background: mix(background, other.background), surface: mix(surface, other.surface), card: mix(card, other.card), cardHighlight: mix(cardHighlight, other.cardHighlight), textPrimary: mix(textPrimary, other.textPrimary), textSecondary: mix(textSecondary, other.textSecondary), textTertiary: mix(textTertiary, other.textTertiary), textMuted: mix(textMuted, other.textMuted), textDisabled: mix(textDisabled, other.textDisabled), divider: mix(divider, other.divider), border: mix(border, other.border), glowBlue: mix(glowBlue, other.glowBlue), glowBlueDim: mix(glowBlueDim, other.glowBlueDim), gradientTop: mix(gradientTop, other.gradientTop), gradientMid: mix(gradientMid, other.gradientMid), gradientBottom: mix(gradientBottom, other.gradientBottom), gridDot: mix(gridDot, other.gridDot), shadow: mix(shadow, other.shadow), success: mix(success, other.success), warning: mix(warning, other.warning), error: mix(error, other.error), info: mix(info, other.info), amber: mix(amber, other.amber), purple: mix(purple, other.purple), pendingAmber: mix(pendingAmber, other.pendingAmber), pendingBackground: mix(pendingBackground, other.pendingBackground), statusPending: mix(statusPending, other.statusPending), statusConfirmed: mix(statusConfirmed, other.statusConfirmed), statusCancelled: mix(statusCancelled, other.statusCancelled), statusRejected: mix(statusRejected, other.statusRejected), statusCompleted: mix(statusCompleted, other.statusCompleted), statusInProgress: mix(statusInProgress, other.statusInProgress), statusWaiting: mix(statusWaiting, other.statusWaiting),
    );
  }
}

extension AppColorTokensContext on BuildContext {
  AppColorTokens get appColors => Theme.of(this).extension<AppColorTokens>()!;
}

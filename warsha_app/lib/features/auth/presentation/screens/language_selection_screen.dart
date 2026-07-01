import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/app.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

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
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  // ── Logo ──────────────────────────────────────────────
                  Center(
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.glowBlue, Color(0xFF1E40AF)],
                        ),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.glowBlue.withValues(alpha: 0.4),
                            blurRadius: 32,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.build_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.selectLanguage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.chooseYourLanguage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 40),
                  _LanguageCard(
                    flag: '🇪🇬',
                    title: l10n.arabic,
                    textDirection: TextDirection.rtl,
                    onTap: () => _selectLanguage(context, 'ar'),
                  ),
                  const SizedBox(height: 14),
                  _LanguageCard(
                    flag: '🇬🇧',
                    title: l10n.english,
                    textDirection: TextDirection.ltr,
                    onTap: () => _selectLanguage(context, 'en'),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectLanguage(BuildContext context, String code) async {
    final prefs = sl<SharedPreferences>();
    await prefs.setString(AppConstants.localeKey, code);
    await prefs.setBool(AppConstants.languageSelectedKey, true);
    if (!context.mounted) return;
    WarshaLocaleScope.of(context).setLocale(Locale(code));
    context.go('/onboarding');
  }
}

class _LanguageCard extends StatelessWidget {
  final String flag;
  final String title;
  final TextDirection textDirection;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.flag,
    required this.title,
    required this.textDirection,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.97,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Directionality(
          textDirection: textDirection,
          child: Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF4B5563),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

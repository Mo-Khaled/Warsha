import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/warsha_logo_widget.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _minimumSplashDuration = Duration(milliseconds: 1000);

  late final AnimationController _controller;
  late final Animation<double> _progress;
  late final Animation<double> _intro;
  late final Animation<double> _logoScale;
  bool _minimumDurationElapsed = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _progress = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _intro = CurvedAnimation(
      parent: _controller,
      curve: Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0, 1, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();
    Future<void>.delayed(_minimumSplashDuration, () {
      if (!mounted) return;
      _minimumDurationElapsed = true;
      _navigateWhenReady(context.read<AuthBloc>().state);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) => _navigateWhenReady(state),
      child: Scaffold(
        backgroundColor: context.appColors.background,
        body: Container(
          width: double.infinity,
          height: double.infinity,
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
          child: SafeArea(
            child: Column(
              children: [
                Spacer(flex: 3),
                FadeTransition(
                  opacity: _intro,
                  child: AnimatedBuilder(
                    animation: _intro,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, (1 - _intro.value) * 18),
                      child: child,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ScaleTransition(
                          scale: _logoScale,
                          child: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: context.appColors.glowBlue
                                      .withValues(alpha: 0.45),
                                  blurRadius: 40,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: WarshaLogo(size: 112),
                          ),
                        ),
                        SizedBox(height: 28),
                        Text(
                          'Warsha',
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¾Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¹ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â¹Ãƒâ€¦Ã¢â‚¬Å“ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â¹Ãƒâ€¦Ã¢â‚¬Å“ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â´ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â¹Ãƒâ€¦Ã¢â‚¬Å“ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â©',
                          style: TextStyle(
                            color: context.appColors.textMuted,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Your trusted workshop, one tap away.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.appColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Spacer(flex: 4),
                AnimatedBuilder(
                  animation: _progress,
                  builder: (context, _) => SizedBox(
                    width: 112,
                    height: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: ColoredBox(color: Color(0x22FFFFFF)),
                          ),
                          FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: _progress.value.clamp(0.0, 1.0),
                            child: ColoredBox(color: context.appColors.glowBlue),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  S.of(context)?.loadingYourGarage ?? 'Loading your garage...',
                  style: TextStyle(
                    color: context.appColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateWhenReady(AuthState state) {
    if (!_minimumDurationElapsed || _hasNavigated) return;
    if (state is AuthInitial || state is AuthLoading) return;

    _hasNavigated = true;
    if (state is Authenticated) {
      context.go(_homeRouteForRole(state.user.role));
      return;
    }

    if (state is OtpRequired) {
      context.go('/verify-otp');
      return;
    }

    final prefs = sl<SharedPreferences>();
    final languageSelected =
        (prefs.getBool(AppConstants.languageSelectedKey) ?? false) ||
        prefs.containsKey(AppConstants.localeKey);
    if (!languageSelected) {
      if (!mounted) return;
      context.go('/language-select');
      return;
    }

    final completedOnboarding =
        prefs.getBool(AppConstants.onboardingKey) ?? false;
    if (!mounted) return;
    context.go(completedOnboarding ? '/login' : '/onboarding');
  }

  String _homeRouteForRole(String role) {
    if (role == 'ADMIN') return '/admin/home';
    if (role == 'WORKSHOP_OWNER') return '/workshop/home';
    return '/customer/home';
  }
}

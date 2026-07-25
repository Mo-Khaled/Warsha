import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/error/auth_error_codes.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/warsha_logo_widget.dart';
import 'package:warsha_app/features/auth/domain/use_cases/parse_auth_error_use_case.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final prefs = sl<SharedPreferences>();
    final saved = prefs.getString(AppConstants.rememberedEmailKey);
    if (saved == null || !mounted) return;
    setState(() {
      _emailController.text = saved;
      _rememberMe = true;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          _persistRememberedEmail();
        } else if (state is AuthError &&
            state.code == AuthErrorCodes.accountDisabled) {
          context.push('/account-disabled');
        } else if (state is AuthError) {
          final parseError = ParseAuthErrorUseCase();
          final result = parseError(state.message);
          switch (result.target) {
            case AuthErrorTarget.password:
              setState(() => _passwordError = result.message);
            case AuthErrorTarget.email:
              setState(() => _emailError = result.message);
            case AuthErrorTarget.generic:
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(result.message),
                  backgroundColor: context.appColors.error,
                ),
              );
          }
        }
      },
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
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: 64),
                          // ── Logo / Brand ─────────────────────────────────
                          EntranceFadeSlide(
                            delay: Duration.zero,
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: context.appColors.glowBlue
                                          .withValues(alpha: 0.45),
                                      blurRadius: 36,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: WarshaLogo(size: 96),
                              ),
                            ),
                          ),
                          SizedBox(height: 24),
                          EntranceFadeSlide(
                            delay: Duration(milliseconds: 90),
                            child: Text(
                              l10n.welcome,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: context.appColors.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          SizedBox(height: 6),
                          EntranceFadeSlide(
                            delay: Duration(milliseconds: 90),
                            child: Text(
                              l10n.signInToContinue,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: context.appColors.textTertiary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),

                          // ── Fields ───────────────────────────────────────
                          EntranceFadeSlide(
                            delay: const Duration(milliseconds: 170),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppTextField(
                                  controller: _emailController,
                                  label: l10n.email,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  prefixIcon: const Icon(Icons.email_outlined),
                                  errorText: _emailError,
                                  onChanged: (_) {
                                    if (_emailError != null) {
                                      setState(() => _emailError = null);
                                    }
                                  },
                                  validator: (v) => v == null || v.isEmpty
                                      ? l10n.email
                                      : null,
                                ),
                                SizedBox(height: 16),
                                AppTextField(
                                  controller: _passwordController,
                                  label: l10n.password,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: [AutofillHints.password],
                                  onFieldSubmitted: (_) => _onLogin(),
                                  prefixIcon: Icon(Icons.lock_outline_rounded),
                                  errorText: _passwordError,
                                  onChanged: (_) {
                                    if (_passwordError != null) {
                                      setState(() => _passwordError = null);
                                    }
                                  },
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: context.appColors.textTertiary,
                                    ),
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                  validator: (v) => v == null || v.isEmpty
                                      ? l10n.password
                                      : null,
                                ),
                                Row(
                                  children: [
                                    SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: Checkbox(
                                        value: _rememberMe,
                                        activeColor: context.appColors.glowBlue,
                                        onChanged: (v) => setState(
                                          () => _rememberMe = v ?? false,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      l10n.rememberMe,
                                      style: TextStyle(
                                        color: context.appColors.textMuted,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Spacer(),
                                    TextButton(
                                      onPressed: () =>
                                          context.push('/forgot-password'),
                                      child: Text(
                                        l10n.forgotPassword,
                                        style: TextStyle(
                                          color: context.appColors.glowBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8),

                          // ── Submit ───────────────────────────────────────
                          EntranceFadeSlide(
                            delay: Duration(milliseconds: 250),
                            child: BlocSelector<AuthBloc, AuthState, bool>(
                              selector: (state) => state is AuthLoading,
                              builder: (context, isLoading) => AppButton(
                                text: l10n.login,
                                isLoading: isLoading,
                                onPressed: isLoading ? null : _onLogin,
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                          EntranceFadeSlide(
                            delay: Duration(milliseconds: 320),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.dontHaveAccount,
                                  style: TextStyle(
                                    color: context.appColors.textMuted,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => context.push('/register'),
                                  child: Text(
                                    l10n.register,
                                    style: TextStyle(
                                      color: context.appColors.glowBlue,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _persistRememberedEmail() async {
    final prefs = sl<SharedPreferences>();
    if (_rememberMe) {
      await prefs.setString(
        AppConstants.rememberedEmailKey,
        _emailController.text.trim(),
      );
    } else {
      await prefs.remove(AppConstants.rememberedEmailKey);
    }
  }

  void _onLogin() {
    setState(() {
      _emailError = null;
      _passwordError = null;
    });
    if (!_formKey.currentState!.validate()) return;
    TextInput.finishAutofillContext();
    context.read<AuthBloc>().add(
      LoginRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }
}

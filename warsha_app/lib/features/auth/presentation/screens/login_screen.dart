import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/warsha_logo_widget.dart';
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
        } else if (state is AuthError) {
          final msg = state.message;
          final m = msg.toLowerCase();
          final mentionsEmail = m.contains('email') ||
              m.contains('account') ||
              m.contains('not found') ||
              m.contains('user');
          final mentionsPasswordOnly = !mentionsEmail &&
              (m.contains('password') ||
                  m.contains('credentials') ||
                  m.contains('incorrect'));
          if (mentionsPasswordOnly) {
            setState(() => _passwordError = msg);
          } else if (mentionsEmail || m.contains('invalid')) {
            final display = (m.contains('invalid') && m.contains('password'))
                ? 'No account found with this email address.'
                : msg;
            setState(() => _emailError = display);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg), backgroundColor: AppColors.error),
            );
          }
        }
      },
      child: Scaffold(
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 64),
                        // ── Logo / Brand ─────────────────────────────────
                        EntranceFadeSlide(
                          delay: Duration.zero,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.glowBlue
                                        .withValues(alpha: 0.45),
                                    blurRadius: 36,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const WarshaLogo(size: 96),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        EntranceFadeSlide(
                          delay: const Duration(milliseconds: 90),
                          child: Text(
                            l10n.welcome,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        EntranceFadeSlide(
                          delay: const Duration(milliseconds: 90),
                          child: Text(
                            'Sign in to continue',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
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
                                validator: (v) =>
                                    v == null || v.isEmpty ? l10n.email : null,
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                controller: _passwordController,
                                label: l10n.password,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                onFieldSubmitted: (_) => _onLogin(),
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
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
                                    color: const Color(0xFF6B7280),
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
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
                                      activeColor: AppColors.glowBlue,
                                      onChanged: (v) => setState(
                                        () => _rememberMe = v ?? false,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Remember Me',
                                    style: TextStyle(
                                      color: Color(0xFF9CA3AF),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: () =>
                                        context.push('/forgot-password'),
                                    child: Text(
                                      l10n.forgotPassword,
                                      style: const TextStyle(
                                        color: AppColors.glowBlue,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // ── Submit ───────────────────────────────────────
                        EntranceFadeSlide(
                          delay: const Duration(milliseconds: 250),
                          child: BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) => AppButton(
                              text: l10n.login,
                              isLoading: state is AuthLoading,
                              onPressed:
                                  state is AuthLoading ? null : _onLogin,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        EntranceFadeSlide(
                          delay: const Duration(milliseconds: 320),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.dontHaveAccount,
                                style:
                                    const TextStyle(color: Color(0xFF9CA3AF)),
                              ),
                              TextButton(
                                onPressed: () => context.push('/register'),
                                child: Text(
                                  l10n.register,
                                  style: const TextStyle(
                                    color: AppColors.glowBlue,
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
          ],
        ),
      ),
    );
  }

  Future<void> _persistRememberedEmail() async {
    final prefs = sl<SharedPreferences>();
    if (_rememberMe) {
      await prefs.setString(
          AppConstants.rememberedEmailKey, _emailController.text.trim());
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

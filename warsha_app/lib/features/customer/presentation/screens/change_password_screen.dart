import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/features/auth/data/models/change_password_request_model.dart';
import 'package:warsha_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:warsha_app/features/auth/presentation/widgets/password_requirements.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _newPasswordFocusNode = FocusNode();
  bool _loading = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    _newPasswordFocusNode.dispose();
    super.dispose();
  }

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
            child: Column(
              children: [
                // ── Top bar ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => context.pop(),
                      ),
                      Expanded(
                        child: Text(
                          l10n.changePassword,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                // ── Form ─────────────────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ── Icon header ───────────────────────────────
                          Center(
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.glowBlue.withValues(alpha: 0.13),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.glowBlue.withValues(
                                    alpha: 0.25,
                                  ),
                                ),
                              ),
                              child: const Icon(
                                Icons.lock_rounded,
                                color: AppColors.glowBlue,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Center(
                            child: Text(
                              'Keep your account secure',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // ── Current password ──────────────────────────
                          AppTextField(
                            controller: _currentController,
                            label: l10n.currentPassword,
                            obscureText: _obscureCurrent,
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureCurrent
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: const Color(0xFF6B7280),
                              ),
                              onPressed: () => setState(
                                () => _obscureCurrent = !_obscureCurrent,
                              ),
                            ),
                            validator: (v) =>
                                v == null || v.isEmpty ? l10n.required : null,
                          ),
                          const SizedBox(height: 20),

                          // ── Divider ───────────────────────────────────
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: AppColors.darkBorder.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  'New password',
                                  style: TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: AppColors.darkBorder.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // ── New password + popover ────────────────────
                          AppTextField(
                            controller: _newController,
                            focusNode: _newPasswordFocusNode,
                            label: l10n.newPassword,
                            obscureText: _obscureNew,
                            prefixIcon: const Icon(Icons.lock_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureNew
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: const Color(0xFF6B7280),
                              ),
                              onPressed: () =>
                                  setState(() => _obscureNew = !_obscureNew),
                            ),
                            validator: (v) {
                              final ruleError = PasswordRules.validate(v, l10n);
                              if (ruleError != null) return ruleError;
                              if (v == _currentController.text) {
                                return 'New password must be different from your current password.';
                              }
                              return null;
                            },
                          ),
                          PasswordStrengthPopover(
                            controller: _newController,
                            focusNode: _newPasswordFocusNode,
                          ),
                          const SizedBox(height: 16),

                          // ── Confirm password ──────────────────────────
                          AppTextField(
                            controller: _confirmController,
                            label: l10n.confirmPassword,
                            obscureText: _obscureConfirm,
                            prefixIcon: const Icon(Icons.lock_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: const Color(0xFF6B7280),
                              ),
                              onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return l10n.required;
                              if (v.trim() != _newController.text.trim()) {
                                return l10n.passwordsDoNotMatch;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 36),

                          AppButton(
                            text: l10n.updatePassword,
                            isLoading: _loading,
                            onPressed: _loading ? null : _onSubmit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final result = await sl<AuthRepository>().changePassword(
      ChangePasswordRequestModel(
        currentPassword: _currentController.text,
        newPassword: _newController.text.trim(),
      ),
    );
    setState(() => _loading = false);
    if (!mounted) return;
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
          backgroundColor: AppColors.error,
        ),
      ),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context)!.passwordUpdated),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      },
    );
  }
}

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
              child: Column(
                children: [
                  // ── Top bar ──────────────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: context.appColors.textPrimary,
                            size: 20,
                          ),
                          onPressed: () => context.pop(),
                        ),
                        Expanded(
                          child: Text(
                            l10n.changePassword,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.appColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        SizedBox(width: 48),
                      ],
                    ),
                  ),

                  // ── Form ─────────────────────────────────────────────────
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(24, 16, 24, 32),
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
                                  color: context.appColors.glowBlue.withValues(
                                    alpha: 0.13,
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: context.appColors.glowBlue
                                        .withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Icon(
                                  Icons.lock_rounded,
                                  color: context.appColors.glowBlue,
                                  size: 28,
                                ),
                              ),
                            ),
                            SizedBox(height: 8),
                            Center(
                              child: Text(
                                'Keep your account secure',
                                style: TextStyle(
                                  color: context.appColors.textTertiary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            SizedBox(height: 32),

                            // ── Current password ──────────────────────────
                            AppTextField(
                              controller: _currentController,
                              label: l10n.currentPassword,
                              obscureText: _obscureCurrent,
                              prefixIcon: Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureCurrent
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: context.appColors.textTertiary,
                                ),
                                onPressed: () => setState(
                                  () => _obscureCurrent = !_obscureCurrent,
                                ),
                              ),
                              validator: (v) =>
                                  v == null || v.isEmpty ? l10n.required : null,
                            ),
                            SizedBox(height: 20),

                            // ── Divider ───────────────────────────────────
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: context.appColors.border.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    'New password',
                                    style: TextStyle(
                                      color: context.appColors.textTertiary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: context.appColors.border.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),

                            // ── New password + popover ────────────────────
                            AppTextField(
                              controller: _newController,
                              focusNode: _newPasswordFocusNode,
                              label: l10n.newPassword,
                              obscureText: _obscureNew,
                              prefixIcon: Icon(Icons.lock_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureNew
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: context.appColors.textTertiary,
                                ),
                                onPressed: () =>
                                    setState(() => _obscureNew = !_obscureNew),
                              ),
                              validator: (v) {
                                final ruleError = PasswordRules.validate(
                                  v,
                                  l10n,
                                );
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
                            SizedBox(height: 16),

                            // ── Confirm password ──────────────────────────
                            AppTextField(
                              controller: _confirmController,
                              label: l10n.confirmPassword,
                              obscureText: _obscureConfirm,
                              prefixIcon: Icon(Icons.lock_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: context.appColors.textTertiary,
                                ),
                                onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return l10n.required;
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
          backgroundColor: context.appColors.error,
        ),
      ),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context)!.passwordUpdated),
            backgroundColor: context.appColors.success,
          ),
        );
        context.pop();
      },
    );
  }
}

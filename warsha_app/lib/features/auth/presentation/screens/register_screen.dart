import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/error/auth_error_codes.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/haptics.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/auth/presentation/widgets/password_requirements.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameArController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  late final AnimationController _shakeController;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _selectedRole = 'CUSTOMER';
  String? _emailError;
  String? _phoneError;
  String? _rejectedPhone;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameArController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _shakeInvalidForm() {
    Haptics.medium();
    _shakeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is OtpRequired) {
          context.go('/verify-otp');
        } else if (state is AuthError) {
          final msg = state.message;
          if (state.code == AuthErrorCodes.phoneAlreadyExists) {
            setState(() {
              _rejectedPhone = _normalizedPhone;
              _phoneError =
                  'This phone number is already associated with an existing account. Please sign in or use a different phone number.';
            });
          } else if (state.code == AuthErrorCodes.emailAlreadyExists ||
              _isEmailError(msg)) {
            setState(() => _emailError = msg);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg), backgroundColor: context.appColors.error),
            );
          }
        }
      },
      child: DarkScaffold(
        title: l10n.register,
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: AnimatedBuilder(
            animation: _shakeController,
            builder: (context, child) => Transform.translate(
              offset: Offset(_shakeOffset(_shakeController.value), 0),
              child: child,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                AppTextField(
                  controller: _nameController,
                  focusNode: _nameFocusNode,
                  label: l10n.fullName,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _emailFocusNode.requestFocus(),
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  validator: (v) =>
                      v == null || v.isEmpty ? l10n.fullName : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _nameArController,
                  label: l10n.fullNameArabic,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _emailFocusNode.requestFocus(),
                  prefixIcon: const Icon(Icons.language_rounded),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    l10n.fullNameArabicHint,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.appColors.textTertiary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailController,
                  focusNode: _emailFocusNode,
                  label: l10n.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _phoneFocusNode.requestFocus(),
                  prefixIcon: const Icon(Icons.email_outlined),
                  errorText: _emailError,
                  onChanged: (_) {
                    if (_emailError != null) setState(() => _emailError = null);
                  },
                  validator: (v) =>
                      v == null || v.isEmpty ? l10n.email : null,
                ),
                SizedBox(height: 16),
                AppTextField(
                  controller: _phoneController,
                  focusNode: _phoneFocusNode,
                  label: l10n.phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
                  prefixIcon: Icon(Icons.phone_outlined),
                  errorText: _phoneError,
                  onChanged: (_) => _clearRejectedPhoneIfChanged(),
                  validator: _validatePhone,
                ),
                SizedBox(height: 16),
                AppTextField(
                  controller: _passwordController,
                  focusNode: _passwordFocusNode,
                  label: l10n.password,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) =>
                      _confirmPasswordFocusNode.requestFocus(),
                  prefixIcon: Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: context.appColors.textTertiary,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: (v) => PasswordRules.validate(v, l10n),
                ),
                PasswordStrengthPopover(
                  controller: _passwordController,
                  focusNode: _passwordFocusNode,
                ),
                SizedBox(height: 16),
                AppTextField(
                  controller: _confirmPasswordController,
                  focusNode: _confirmPasswordFocusNode,
                  label: l10n.confirmPassword,
                  obscureText: _obscureConfirmPassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _onRegister(),
                  prefixIcon: Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: context.appColors.textTertiary,
                    ),
                    onPressed: () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return l10n.required;
                    if (v.trim() != _passwordController.text.trim()) {
                      return l10n.passwordsDoNotMatch;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 24),
                Text(
                  l10n.registerAs,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _RoleCard(
                        icon: Icons.person_rounded,
                        label: l10n.customer,
                        isSelected: _selectedRole == 'CUSTOMER',
                        onTap: () => setState(() => _selectedRole = 'CUSTOMER'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _RoleCard(
                        icon: Icons.build_rounded,
                        label: l10n.workshopOwner,
                        isSelected: _selectedRole == 'WORKSHOP_OWNER',
                        onTap: () => setState(
                          () => _selectedRole = 'WORKSHOP_OWNER',
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                BlocSelector<AuthBloc, AuthState, bool>(
                  selector: (state) => state is AuthLoading,
                  builder: (context, isLoading) => AppButton(
                    text: l10n.register,
                    isLoading: isLoading,
                    onPressed: isLoading || _isRejectedPhoneUnchanged
                        ? null
                        : _onRegister,
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.alreadyHaveAccount,
                      style: TextStyle(color: context.appColors.textMuted),
                    ),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: Text(
                        l10n.login,
                        style: TextStyle(
                          color: context.appColors.glowBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _shakeOffset(double t) {
    // Decaying oscillation: a few quick side-to-side wobbles that settle.
    return sin(t * pi * 6) * 10 * (1 - t);
  }

  String? _validatePhone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Phone number is required';
    final digits = v.replaceAll(RegExp(r'[\s\-\+\(\)]'), '');
    final local = digits.startsWith('20') ? digits.substring(2) : digits;
    if (!RegExp(r'^01[0125]\d{8}$').hasMatch(local)) {
      return 'Enter a valid Egyptian mobile number\n(e.g. 01012345678)';
    }
    return null;
  }

  bool _isEmailError(String msg) {
    final m = msg.toLowerCase();
    return m.contains('email') &&
        (m.contains('already') ||
            m.contains('taken') ||
            m.contains('exist') ||
            m.contains('use') ||
            m.contains('duplicate'));
  }

  String get _normalizedPhone =>
      _phoneController.text.trim().replaceAll(RegExp(r'[\s\-\+\(\)]'), '');

  bool get _isRejectedPhoneUnchanged =>
      _phoneError != null &&
      _rejectedPhone != null &&
      _normalizedPhone == _rejectedPhone;

  void _clearRejectedPhoneIfChanged() {
    if (_phoneError == null) return;
    if (_normalizedPhone == _rejectedPhone) return;
    setState(() {
      _phoneError = null;
      _rejectedPhone = null;
    });
  }

  void _onRegister() {
    if (_isRejectedPhoneUnchanged) return;
    setState(() {
      _emailError = null;
      if (_normalizedPhone != _rejectedPhone) {
        _phoneError = null;
        _rejectedPhone = null;
      }
    });
    if (!_formKey.currentState!.validate()) {
      _shakeInvalidForm();
      return;
    }
    context.read<AuthBloc>().add(
      RegisterRequested(
        fullName: _nameController.text.trim(),
        nameAr: _nameArController.text.trim().isEmpty
            ? null
            : _nameArController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text.trim(),
        role: _selectedRole,
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: isSelected
              ? context.appColors.glowBlue.withValues(alpha: 0.15)
              : context.appColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? context.appColors.glowBlue
                : context.appColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 28,
              color: isSelected ? context.appColors.glowBlue : context.appColors.textTertiary,
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? context.appColors.textPrimary : context.appColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

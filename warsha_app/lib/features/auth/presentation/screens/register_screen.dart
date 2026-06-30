import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/error/auth_error_codes.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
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

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _selectedRole = 'CUSTOMER';
  String? _emailError;
  String? _phoneError;
  String? _rejectedPhone;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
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
              SnackBar(content: Text(msg), backgroundColor: AppColors.error),
            );
          }
        }
      },
      child: DarkScaffold(
        title: l10n.register,
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _nameController,
                  label: l10n.fullName,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  validator: (v) =>
                      v == null || v.isEmpty ? l10n.fullName : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailController,
                  label: l10n.email,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(Icons.email_outlined),
                  errorText: _emailError,
                  onChanged: (_) {
                    if (_emailError != null) setState(() => _emailError = null);
                  },
                  validator: (v) =>
                      v == null || v.isEmpty ? l10n.email : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _phoneController,
                  label: l10n.phone,
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: _phoneError,
                  onChanged: (_) => _clearRejectedPhoneIfChanged(),
                  validator: _validatePhone,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _passwordController,
                  focusNode: _passwordFocusNode,
                  label: l10n.password,
                  obscureText: _obscurePassword,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFF6B7280),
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
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirmPasswordController,
                  label: l10n.confirmPassword,
                  obscureText: _obscureConfirmPassword,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFF6B7280),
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
                const SizedBox(height: 24),
                Text(
                  l10n.registerAs,
                  style: const TextStyle(
                    color: Colors.white,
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
                    const SizedBox(width: 12),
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
                const SizedBox(height: 24),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) => AppButton(
                    text: l10n.register,
                    isLoading: state is AuthLoading,
                    onPressed: state is AuthLoading || _isRejectedPhoneUnchanged
                        ? null
                        : _onRegister,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.alreadyHaveAccount,
                      style: const TextStyle(color: Color(0xFF9CA3AF)),
                    ),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: Text(
                        l10n.login,
                        style: const TextStyle(
                          color: AppColors.glowBlue,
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
    );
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
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      RegisterRequested(
        fullName: _nameController.text.trim(),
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.glowBlue.withValues(alpha: 0.15)
              : AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.glowBlue
                : AppColors.darkBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 28,
              color: isSelected ? AppColors.glowBlue : const Color(0xFF6B7280),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

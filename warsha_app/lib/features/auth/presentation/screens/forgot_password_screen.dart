import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is PasswordResetCodeSent) {
          context.push('/reset-password', extra: state.email);
        } else if (state is AuthError) {
          final msg = state.message;
          final m = msg.toLowerCase();
          if (m.contains('email') ||
              m.contains('not found') ||
              m.contains('not registered')) {
            setState(() => _emailError = msg);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg), backgroundColor: context.appColors.error),
            );
          }
        }
      },
      child: DarkScaffold(
        title: l10n.forgotPassword,
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: context.appColors.glowBlue.withValues(alpha: 0.13),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.appColors.glowBlue.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Icon(
                      Icons.lock_reset_rounded,
                      color: context.appColors.glowBlue,
                      size: 28,
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  l10n.forgotPasswordTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  l10n.forgotPasswordDescription,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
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
                      v == null || v.trim().isEmpty ? l10n.required : null,
                ),
                const SizedBox(height: 24),
                BlocSelector<AuthBloc, AuthState, bool>(
                  selector: (state) => state is AuthLoading,
                  builder: (context, isLoading) => AppButton(
                    text: l10n.sendResetCode,
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _onForgotPassword,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onForgotPassword() {
    setState(() => _emailError = null);
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      ForgotPasswordRequested(email: _emailController.text.trim()),
    );
  }
}

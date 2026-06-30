import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/features/user/presentation/bloc/user_cubit.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _initialized = false;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserCubit, UserState>(
      listener: (context, state) {
        if (state is UserLoaded && _initialized) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        } else if (state is UserError) {
          final msg = state.message;
          if (msg.toLowerCase().contains('name')) {
            setState(() => _nameError = msg);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg), backgroundColor: AppColors.error),
            );
          }
        }
      },
      builder: (context, state) {
        if (state is UserLoaded && !_initialized) {
          _nameController.text = state.user.fullName;
          _initialized = true;
        }

        final email = state is UserLoaded ? state.user.email : '';
        final phone = state is UserLoaded ? state.user.phone : null;
        final initials = _initials(
          state is UserLoaded ? state.user.fullName : 'W',
        );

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
                    // ── Top bar ──────────────────────────────────────────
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
                          const Expanded(
                            child: Text(
                              'Edit Profile',
                              textAlign: TextAlign.center,
                              style: TextStyle(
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
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // ── Avatar ───────────────────────────────
                              Center(
                                child: Column(
                                  children: [
                                    Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            AppColors.glowBlue,
                                            Color(0xFF1E40AF),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.glowBlue
                                                .withValues(alpha: 0.35),
                                            blurRadius: 20,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          initials,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 26,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Profile Photo',
                                      style: TextStyle(
                                        color: AppColors.glowBlue,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),

                              // ── Name field ───────────────────────────
                              AppTextField(
                                controller: _nameController,
                                label: 'Full Name',
                                prefixIcon: const Icon(
                                  Icons.person_outline_rounded,
                                ),
                                errorText: _nameError,
                                validator: (v) =>
                                    v == null || v.isEmpty
                                    ? 'Name is required'
                                    : null,
                              ),
                              const SizedBox(height: 16),

                              // ── Email (read-only) ────────────────────
                              AppTextField(
                                controller: TextEditingController(text: email),
                                label: 'Email',
                                prefixIcon: const Icon(
                                  Icons.email_outlined,
                                ),
                                readOnly: true,
                              ),
                              const SizedBox(height: 6),
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Text(
                                  "Email address cannot be changed.",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ),

                              if (phone != null) ...[
                                const SizedBox(height: 16),
                                AppTextField(
                                  controller: TextEditingController(text: phone),
                                  label: 'Phone',
                                  prefixIcon: const Icon(
                                    Icons.phone_outlined,
                                  ),
                                  readOnly: true,
                                ),
                                const SizedBox(height: 6),
                                const Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Text(
                                    "Phone number cannot be changed.",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 36),
                              AppButton(
                                text: 'Save Changes',
                                isLoading: state is UserLoading,
                                onPressed: state is UserLoading ? null : _onSave,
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
      },
    );
  }

  void _onSave() {
    setState(() => _nameError = null);
    if (!_formKey.currentState!.validate()) return;
    context.read<UserCubit>().updateProfile(
      fullName: _nameController.text.trim(),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'W';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}

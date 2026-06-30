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
            const SnackBar(content: Text('Profile updated'), backgroundColor: Colors.green),
          );
          context.pop();
        } else if (state is UserError) {
          final msg = state.message;
          final m = msg.toLowerCase();
          if (m.contains('name')) {
            setState(() => _nameError = msg);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg), backgroundColor: Colors.red),
            );
          }
        }
      },
      builder: (context, state) {
        if (state is UserLoaded && !_initialized) {
          _nameController.text = state.user.fullName;
          _initialized = true;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text('Edit Profile', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    controller: _nameController,
                    label: 'Full Name',
                    prefixIcon: const Icon(Icons.person_outlined),
                    errorText: _nameError,
                    validator: (v) => v == null || v.isEmpty ? 'Name is required' : null,
                  ),
                  const SizedBox(height: 16),
                  if (state is UserLoaded)
                    AppTextField(
                      controller: TextEditingController(text: state.user.email),
                      label: 'Email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      readOnly: true,
                    ),
                  const SizedBox(height: 8),
                  Text(
                    "Email can't be changed.",
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  AppButton(
                    text: 'Save Changes',
                    onPressed: state is UserLoading ? null : _onSave,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _onSave() {
    setState(() => _nameError = null);
    if (!_formKey.currentState!.validate()) return;
    context.read<UserCubit>().updateProfile(fullName: _nameController.text.trim());
  }
}

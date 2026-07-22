import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/localization/display_name.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/core/utils/photo_picker.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/loaders/tire_loading_indicator.dart';
import 'package:warsha_app/features/user/presentation/bloc/user_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameArController = TextEditingController();
  bool _initialized = false;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    _nameArController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return BlocConsumer<UserCubit, UserState>(
      listener: (context, state) {
        if (state is UserLoaded && _initialized) {
          context.read<AuthBloc>().add(AuthUserRefreshed(state.user));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.profileUpdatedSuccessfully),
              backgroundColor: context.appColors.success,
            ),
          );
          context.pop();
        } else if (state is UserError) {
          final msg = state.message;
          if (msg.toLowerCase().contains('name')) {
            setState(() => _nameError = msg);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(msg),
                backgroundColor: context.appColors.error,
              ),
            );
          }
        }
      },
      builder: (context, state) {
        if (state is UserLoaded && !_initialized) {
          _nameController.text = state.user.fullName;
          _nameArController.text = state.user.nameAr ?? '';
          _initialized = true;
        }

        final email = state is UserLoaded ? state.user.email : '';
        final phone = state is UserLoaded ? state.user.phone : null;
        final profileImage = state is UserLoaded
            ? state.user.profileImage
            : null;
        final isUploadingPhoto = state is UserLoaded && state.isUploadingPhoto;
        final initials = _initials(
          state is UserLoaded
              ? displayName(context, state.user.fullName, state.user.nameAr)
              : 'W',
        );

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
                      // ── Top bar ──────────────────────────────────────────
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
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
                                l10n.editProfile,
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
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(24, 16, 24, 32),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // ── Avatar ───────────────────────────────
                                Center(
                                  child: Column(
                                    children: [
                                      GestureDetector(
                                        onTap: state is UserLoaded
                                            ? _pickAndUploadPhoto
                                            : null,
                                        child: Container(
                                          width: 72,
                                          height: 72,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                context.appColors.glowBlue,
                                                Color(0xFF1E40AF),
                                              ],
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: context
                                                    .appColors
                                                    .glowBlue
                                                    .withValues(alpha: 0.35),
                                                blurRadius: 20,
                                                offset: Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          child: ClipOval(
                                            child: isUploadingPhoto
                                                ? Center(
                                                    child: TireLoadingIndicator(
                                                      size: 24,
                                                      color: Colors.white,
                                                    ),
                                                  )
                                                : profileImage != null &&
                                                      profileImage.isNotEmpty
                                                ? CachedNetworkImage(
                                                    imageUrl: profileImage,
                                                    width: 72,
                                                    height: 72,
                                                    fit: BoxFit.cover,
                                                    errorWidget: (_, _, _) =>
                                                        Center(
                                                          child: Text(
                                                            initials,
                                                            style: TextStyle(
                                                              color: Colors
                                                                  .white,
                                                              fontSize: 26,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900,
                                                            ),
                                                          ),
                                                        ),
                                                  )
                                                : Center(
                                                    child: Text(
                                                      initials,
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 26,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                      ),
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        l10n.profilePhotoLabel,
                                        style: TextStyle(
                                          color: context.appColors.glowBlue,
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
                                  label: l10n.fullName,
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                  ),
                                  errorText: _nameError,
                                  validator: (v) => v == null || v.isEmpty
                                      ? l10n.nameRequired
                                      : null,
                                ),
                                SizedBox(height: 16),

                                // ── Arabic name (optional) ───────────────
                                AppTextField(
                                  controller: _nameArController,
                                  label: l10n.fullNameArabic,
                                  prefixIcon: Icon(
                                    Icons.language_rounded,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Text(
                                    l10n.fullNameArabicHint,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: context.appColors.textTertiary,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 16),

                                // ── Email (read-only) ────────────────────
                                AppTextField(
                                  controller: TextEditingController(
                                    text: email,
                                  ),
                                  label: l10n.email,
                                  prefixIcon: Icon(Icons.email_outlined),
                                  readOnly: true,
                                ),
                                SizedBox(height: 6),
                                Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Text(
                                    l10n.emailCannotBeChanged,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: context.appColors.textTertiary,
                                    ),
                                  ),
                                ),

                                if (phone != null) ...[
                                  SizedBox(height: 16),
                                  AppTextField(
                                    controller: TextEditingController(
                                      text: phone,
                                    ),
                                    label: l10n.phone,
                                    prefixIcon: Icon(Icons.phone_outlined),
                                    readOnly: true,
                                  ),
                                  SizedBox(height: 6),
                                  Padding(
                                    padding: EdgeInsets.only(left: 4),
                                    child: Text(
                                      l10n.phoneCannotBeChanged,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: context.appColors.textTertiary,
                                      ),
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 36),
                                AppButton(
                                  text: l10n.saveChanges,
                                  isLoading: state is UserLoading,
                                  onPressed: state is UserLoading
                                      ? null
                                      : _onSave,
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
      },
    );
  }

  Future<void> _pickAndUploadPhoto() async {
    final l10n = S.of(context)!;
    try {
      final file = await pickPhotoFile(context, title: l10n.profilePhotoLabel);
      if (file == null || !mounted) return;
      await context.read<UserCubit>().uploadProfilePhoto(file);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.vehiclePhotoPickFailed),
          backgroundColor: context.appColors.error,
        ),
      );
    }
  }

  void _onSave() {
    setState(() => _nameError = null);
    if (!_formKey.currentState!.validate()) return;
    context.read<UserCubit>().updateProfile(
      fullName: _nameController.text.trim(),
      nameAr: _nameArController.text.trim(),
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

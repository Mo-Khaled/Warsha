import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/workshop/data/models/create_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/update_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class EditWorkshopScreen extends StatefulWidget {
  const EditWorkshopScreen({super.key});

  @override
  State<EditWorkshopScreen> createState() => _EditWorkshopScreenState();
}

class _EditWorkshopScreenState extends State<EditWorkshopScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  final _nameFocus = FocusNode();
  final _descriptionFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _addressFocus = FocusNode();

  bool _initialized = false;
  String? _existingId;
  bool _locationWarning = false;
  final Set<String> _selectedServiceIds = {};

  @override
  void initState() {
    super.initState();
    context.read<LookupCubit>().loadAll();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _nameFocus.dispose();
    _descriptionFocus.dispose();
    _phoneFocus.dispose();
    _addressFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MyWorkshopCubit, MyWorkshopState>(
        listener: (context, state) {
          if (state is MyWorkshopLoaded && _initialized) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(S.of(context)!.workshopSaved),
                backgroundColor: AppColors.success,
              ),
            );
            context.pop();
          } else if (state is MyWorkshopError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is MyWorkshopLoaded && !_initialized) {
            final w = state.workshop;
            _nameController.text = w.name;
            _descriptionController.text = w.description ?? '';
            _phoneController.text = w.phone ?? '';
            _addressController.text = w.address ?? '';
            _existingId = w.id;
            _initialized = true;
          }

          final l10n = S.of(context)!;
          return DarkScaffold(
            title: _existingId != null ? l10n.editWorkshop : l10n.createWorkshop,
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_locationWarning && _existingId == null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.pendingBg.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.pendingBg.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_off_outlined,
                              size: 16,
                              color: AppColors.pendingAmber,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.locationUnavailable,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.pendingAmber,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    AppTextField(
                      controller: _nameController,
                      label: l10n.workshopName,
                      prefixIcon: const Icon(Icons.store_outlined),
                      focusNode: _nameFocus,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_descriptionFocus),
                      validator: (v) =>
                          v == null || v.isEmpty ? l10n.required : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _descriptionController,
                      label: l10n.workshopDescription,
                      maxLines: 3,
                      focusNode: _descriptionFocus,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_phoneFocus),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _phoneController,
                      label: l10n.phone,
                      prefixIcon: const Icon(Icons.phone_outlined),
                      keyboardType: TextInputType.phone,
                      focusNode: _phoneFocus,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_addressFocus),
                      validator: (v) =>
                          v == null || v.isEmpty ? l10n.required : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _addressController,
                      label: l10n.address,
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      focusNode: _addressFocus,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _onSave(),
                      validator: (v) =>
                          v == null || v.isEmpty ? l10n.required : null,
                    ),
                    const SizedBox(height: 24),
                    // ── Services selector ────────────────────────────────
                    _ServicesSelector(
                      selectedIds: _selectedServiceIds,
                      onToggle: (id) => setState(() {
                        if (_selectedServiceIds.contains(id)) {
                          _selectedServiceIds.remove(id);
                        } else {
                          _selectedServiceIds.add(id);
                        }
                      }),
                    ),
                    const SizedBox(height: 32),
                    AppButton(
                      text: _existingId != null
                          ? l10n.saveChanges
                          : l10n.createWorkshop,
                      onPressed: state is MyWorkshopLoading ? null : _onSave,
                      isLoading: state is MyWorkshopLoading,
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
    if (!_formKey.currentState!.validate()) return;
    if (_existingId == null && _selectedServiceIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context)!.selectAtLeastOneService),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    _initialized = true;
    final cubit = context.read<MyWorkshopCubit>();

    if (_existingId != null) {
      cubit.updateWorkshop(
        _existingId!,
        UpdateWorkshopRequestModel(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          phone: _phoneController.text.trim(),
          address: _addressController.text.trim(),
        ),
      );
    } else {
      _createWithLocation(cubit);
    }
  }

  Future<void> _createWithLocation(MyWorkshopCubit cubit) async {
    double lat = 0;
    double lng = 0;
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      if (await Geolocator.isLocationServiceEnabled()) {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
          ),
        );
        lat = position.latitude;
        lng = position.longitude;
      } else {
        if (mounted) setState(() => _locationWarning = true);
      }
    } catch (_) {
      if (mounted) setState(() => _locationWarning = true);
    }

    cubit.createWorkshop(
      CreateWorkshopRequestModel(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        latitude: lat,
        longitude: lng,
        serviceIds: _selectedServiceIds.toList(),
      ),
    );
  }
}

// ── Services chip picker ────────────────────────────────────────────────────

class _ServicesSelector extends StatelessWidget {
  const _ServicesSelector({
    required this.selectedIds,
    required this.onToggle,
  });

  final Set<String> selectedIds;
  final void Function(String id) onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return BlocBuilder<LookupCubit, LookupState>(
      buildWhen: (prev, curr) => prev.services != curr.services || prev.isLoading != curr.isLoading,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.services,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 10),
            if (state.isLoading)
              const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: state.services.map((svc) {
                  final selected = selectedIds.contains(svc.id);
                  return FilterChip(
                    label: Text(svc.name),
                    selected: selected,
                    onSelected: (_) => onToggle(svc.id),
                    selectedColor: AppColors.primary.withValues(alpha: 0.25),
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: selected ? AppColors.primary : AppColors.textSecondary,
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary.withValues(alpha: 0.3),
                    ),
                    backgroundColor: AppColors.darkCard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }
}

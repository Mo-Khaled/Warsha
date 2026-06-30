import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/features/workshop/data/models/create_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/update_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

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
  bool _initialized = false;
  String? _existingId;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyWorkshopCubit>()..loadMyWorkshop(),
      child: BlocConsumer<MyWorkshopCubit, MyWorkshopState>(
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
                    AppTextField(
                      controller: _nameController,
                      label: l10n.workshopName,
                      prefixIcon: const Icon(Icons.store_outlined),
                      validator: (v) =>
                          v == null || v.isEmpty ? l10n.required : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _descriptionController,
                      label: l10n.workshopDescription,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _phoneController,
                      label: l10n.phone,
                      prefixIcon: const Icon(Icons.phone_outlined),
                      keyboardType: TextInputType.phone,
                      validator: (v) =>
                          v == null || v.isEmpty ? l10n.required : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _addressController,
                      label: l10n.address,
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      validator: (v) =>
                          v == null || v.isEmpty ? l10n.required : null,
                    ),
                    const SizedBox(height: 32),
                    AppButton(
                      text: _existingId != null
                          ? l10n.saveChanges
                          : l10n.createWorkshop,
                      onPressed:
                          state is MyWorkshopLoading ? null : _onSave,
                      isLoading: state is MyWorkshopLoading,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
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
      }
    } catch (_) {
      // Fall back to 0,0 if location unavailable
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
        serviceIds: [],
      ),
    );
  }
}

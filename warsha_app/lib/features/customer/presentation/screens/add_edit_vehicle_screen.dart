import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/vehicle/data/models/create_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_form_cubit.dart';

class AddEditVehicleScreen extends StatefulWidget {
  const AddEditVehicleScreen({super.key});

  @override
  State<AddEditVehicleScreen> createState() => _AddEditVehicleScreenState();
}

class _AddEditVehicleScreenState extends State<AddEditVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _yearController = TextEditingController();
  final _plateController = TextEditingController();
  final _mileageController = TextEditingController();

  String? _brandId;
  String? _modelId;
  String? _colorId;
  String? _fuelTypeId;
  String? _transmissionTypeId;
  List<VehicleModelLookup> _models = [];

  @override
  void initState() {
    super.initState();
    context.read<LookupCubit>().loadAll();
  }

  @override
  void dispose() {
    _yearController.dispose();
    _plateController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lookupState = context.watch<LookupCubit>().state;

    return BlocListener<VehicleFormCubit, VehicleFormState>(
      listener: (context, state) {
        if (state is VehicleFormSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vehicle saved'), backgroundColor: Colors.green),
          );
          context.pop();
        } else if (state is VehicleFormError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Add Vehicle', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _LookupDropdown(
                  label: 'Brand',
                  items: lookupState.brands,
                  value: _brandId,
                  onChanged: (id) async {
                    setState(() {
                      _brandId = id;
                      _modelId = null;
                      _models = [];
                    });
                    if (id != null) {
                      final models = await context.read<LookupCubit>().getModels(id);
                      setState(() => _models = models);
                    }
                  },
                ),
                const SizedBox(height: 16),
                _ModelDropdown(
                  label: 'Model',
                  items: _models,
                  value: _modelId,
                  onChanged: (id) => setState(() => _modelId = id),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _yearController,
                  label: 'Year',
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _plateController,
                  label: 'Plate Number',
                  prefixIcon: const Icon(Icons.pin_outlined),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                _LookupDropdown(
                  label: 'Color',
                  items: lookupState.colors,
                  value: _colorId,
                  onChanged: (id) => setState(() => _colorId = id),
                ),
                const SizedBox(height: 16),
                _LookupDropdown(
                  label: 'Fuel Type',
                  items: lookupState.fuelTypes,
                  value: _fuelTypeId,
                  onChanged: (id) => setState(() => _fuelTypeId = id),
                ),
                const SizedBox(height: 16),
                _LookupDropdown(
                  label: 'Transmission',
                  items: lookupState.transmissionTypes,
                  value: _transmissionTypeId,
                  onChanged: (id) => setState(() => _transmissionTypeId = id),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _mileageController,
                  label: 'Mileage (km)',
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(Icons.speed_outlined),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 32),
                BlocBuilder<VehicleFormCubit, VehicleFormState>(
                  builder: (context, state) {
                    return AppButton(
                      text: 'Save Vehicle',
                      onPressed: state is VehicleFormSubmitting ? null : _onSave,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    if (_brandId == null || _modelId == null || _colorId == null ||
        _fuelTypeId == null || _transmissionTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all dropdowns'), backgroundColor: Colors.orange),
      );
      return;
    }
    context.read<VehicleFormCubit>().createVehicle(
          CreateVehicleRequestModel(
            brandId: _brandId!,
            modelId: _modelId!,
            year: int.parse(_yearController.text.trim()),
            plateNumber: _plateController.text.trim(),
            colorId: _colorId!,
            fuelTypeId: _fuelTypeId!,
            transmissionTypeId: _transmissionTypeId!,
            mileage: int.parse(_mileageController.text.trim()),
          ),
        );
  }
}

class _LookupDropdown extends StatelessWidget {
  final String label;
  final List<LookupModel> items;
  final String? value;
  final ValueChanged<String?> onChanged;

  const _LookupDropdown({
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: items
          .map((e) => DropdownMenuItem(value: e.id, child: Text(e.name)))
          .toList(),
      onChanged: onChanged,
      validator: (v) => v == null ? 'Required' : null,
    );
  }
}

class _ModelDropdown extends StatelessWidget {
  final String label;
  final List<VehicleModelLookup> items;
  final String? value;
  final ValueChanged<String?> onChanged;

  const _ModelDropdown({
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: items
          .map((e) => DropdownMenuItem(value: e.id, child: Text(e.name)))
          .toList(),
      onChanged: onChanged,
      validator: (v) => v == null ? 'Required' : null,
    );
  }
}

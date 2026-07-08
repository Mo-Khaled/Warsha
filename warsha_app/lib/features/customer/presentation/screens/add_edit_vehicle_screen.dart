import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/egyptian_plate_widget.dart';
import 'package:warsha_app/core/widgets/loaders/tire_loading_indicator.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/vehicle/data/models/create_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/update_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_form_cubit.dart';

// Regex: any Arabic letter and spaces (Arabic Unicode block, U+0621–U+064A)
final _letterInputRegex = RegExp(r'[\sء-ي]');
// Regex: Western + Eastern Arabic digits and spaces
final _digitInputRegex = RegExp(r'[\s\d٠١٢٣٤٥٦٧٨٩]');

// Returns null if valid, an error message otherwise.
// Both fields empty → null (plate is optional).
String? _validatePlate(String letters, String numbers) {
  final l = letters.replaceAll(RegExp(r'\s'), '');
  final n = numbers.replaceAll(RegExp(r'\s'), '');

  if (l.isEmpty && n.isEmpty) return null;

  if (l.isEmpty) return 'Enter at least 1 Arabic letter for the plate';
  if (n.isEmpty) return 'Enter the plate number digits (e.g. 2594)';

  if (l.length > 3) {
    return 'Too many letters — max 3\n(Cairo: 3 letters, Giza: 2 letters, etc.)';
  }
  if (n.length > 4) {
    return 'Too many digits — max 4\n(e.g. 2594 or ٢٥٩٤)';
  }

  if (!RegExp(r'^[\d٠١٢٣٤٥٦٧٨٩]+$').hasMatch(n)) {
    return 'Numbers must be digits only (0–9 or ٠–٩)';
  }

  return null;
}

class AddEditVehicleScreen extends StatefulWidget {
  const AddEditVehicleScreen({super.key});

  @override
  State<AddEditVehicleScreen> createState() => _AddEditVehicleScreenState();
}

class _AddEditVehicleScreenState extends State<AddEditVehicleScreen> {
  final _yearController = TextEditingController();
  final _mileageController = TextEditingController();
  final _plateLettersController = TextEditingController();
  final _plateNumbersController = TextEditingController();
  final _imagePicker = ImagePicker();

  String? _brandId;
  String? _brandName;
  String? _modelId;
  String? _modelName;
  String? _colorId;
  String? _colorName;
  String? _transmissionTypeId;
  String? _transmissionTypeName;
  EgyptianPlateType _plateType = EgyptianPlateType.private;
  File? _selectedImageFile;

  // Show plate errors only after user has touched a plate field
  bool _plateTouched = false;

  // Set once from the route's `extra` on first didChangeDependencies. A
  // non-null value means this screen is editing that vehicle rather than
  // creating a new one.
  VehicleModel? _editingVehicle;
  bool _prefilled = false;
  bool _saveSucceeded = false;

  bool get _isEditMode => _editingVehicle != null;

  @override
  void initState() {
    super.initState();
    context.read<LookupCubit>().loadAll();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    final extra = GoRouterState.of(context).extra;
    if (extra is VehicleModel) {
      _editingVehicle = extra;
      _colorId = extra.colorId;
      _colorName = extra.colorName;
      _transmissionTypeId = extra.transmissionTypeId;
      _transmissionTypeName = extra.transmissionTypeName;
      _mileageController.text = '${extra.mileage}';
    }
    _prefilled = true;
  }

  @override
  void dispose() {
    _yearController.dispose();
    _mileageController.dispose();
    _plateLettersController.dispose();
    _plateNumbersController.dispose();
    super.dispose();
  }

  String? get _plateError => _plateTouched
      ? _validatePlate(
          _plateLettersController.text,
          _plateNumbersController.text,
        )
      : null;

  @override
  Widget build(BuildContext context) {
    final lookupState = context.watch<LookupCubit>().state;
    final selectedModels = _brandId == null
        ? const <VehicleModelLookup>[]
        : lookupState.modelsFor(_brandId!);

    return BlocListener<VehicleFormCubit, VehicleFormState>(
      listener: (context, state) {
        if (state is VehicleFormSuccess) {
          final router = GoRouter.of(context);
          setState(() => _saveSucceeded = true);
          Future.delayed(const Duration(milliseconds: 650), () {
            if (mounted) router.pop(state.vehicle);
          });
        } else if (state is VehicleFormError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: DarkScaffold(
        title: _isEditMode ? 'Edit Vehicle' : 'Add Vehicle',
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            16,
            24,
            MediaQuery.paddingOf(context).bottom + 32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isEditMode) ...[
                _ImmutableVehicleSummary(vehicle: _editingVehicle!),
                const SizedBox(height: 20),
              ],
              _VehiclePhotoPicker(
                selectedImageFile: _selectedImageFile,
                currentImageUrl: _editingVehicle?.imageUrl,
                onPick: _pickVehiclePhoto,
                onClear: _selectedImageFile == null
                    ? null
                    : () => setState(() => _selectedImageFile = null),
              ),
              const SizedBox(height: 20),
              if (!_isEditMode) ...[
                _PickerField(
                  label: 'Brand',
                  value: _brandName,
                  icon: Icons.directions_car_filled_outlined,
                  onTap: () => _pickBrand(lookupState.brands),
                ),
                const SizedBox(height: 16),
                _PickerField(
                  label: 'Model',
                  value: _modelName,
                  icon: Icons.directions_car_outlined,
                  enabled: selectedModels.isNotEmpty,
                  placeholder: _brandId == null
                      ? 'Select a brand first'
                      : 'Select model',
                  onTap: selectedModels.isEmpty
                      ? null
                      : () => _pickModel(selectedModels),
                ),
                const SizedBox(height: 16),
                _PickerField(
                  label: 'Year',
                  value: _yearController.text.isEmpty
                      ? null
                      : _yearController.text,
                  icon: Icons.calendar_today_outlined,
                  onTap: _pickYear,
                ),
                const SizedBox(height: 16),
              ],
              _PickerField(
                label: 'Color',
                value: _colorName,
                icon: Icons.palette_outlined,
                onTap: () => _pickColor(lookupState.colors),
              ),
              const SizedBox(height: 16),
              _PickerField(
                label: 'Transmission',
                value: _transmissionTypeName,
                icon: Icons.settings_outlined,
                enabled: lookupState.transmissionTypes.isNotEmpty,
                placeholder: lookupState.transmissionTypes.isEmpty
                    ? 'Loading...'
                    : 'Select transmission',
                onTap: lookupState.transmissionTypes.isEmpty
                    ? null
                    : () =>
                          _pickTransmissionType(lookupState.transmissionTypes),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _mileageController,
                label: 'Mileage (km)',
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.speed_outlined),
              ),
              const SizedBox(height: 24),

              if (!_isEditMode) ...[
                // ── Plate Type dropdown ─────────────────────────────
                _DarkDropdownMenu<EgyptianPlateType>(
                  label: 'Plate Type',
                  items: EgyptianPlateType.values
                      .map((t) => DropdownMenuEntry(value: t, label: t.label))
                      .toList(),
                  initialValue: _plateType,
                  onSelected: (t) {
                    if (t != null) setState(() => _plateType = t);
                  },
                ),
                const SizedBox(height: 12),

                // ── Egyptian Plate Section ──────────────────────────
                _PlateSection(
                  plateType: _plateType,
                  lettersController: _plateLettersController,
                  numbersController: _plateNumbersController,
                  errorText: _plateError,
                  onTypeChanged: (t) => setState(() => _plateType = t),
                  onChanged: () => setState(() => _plateTouched = true),
                ),
                const SizedBox(height: 32),
              ],

              BlocBuilder<VehicleFormCubit, VehicleFormState>(
                builder: (context, state) {
                  return _GlowSaveButton(
                    text: _isEditMode ? 'Save Changes' : 'Save Vehicle',
                    isLoading: state is VehicleFormSubmitting,
                    isSuccess: _saveSucceeded,
                    onTap: state is VehicleFormSubmitting || _saveSucceeded
                        ? null
                        : _onSave,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickBrand(List<LookupModel> brands) async {
    final selected = await _showSearchablePicker<LookupModel>(
      context,
      title: 'Select Brand',
      items: brands,
      labelOf: (b) => b.name,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _brandId = selected.id;
      _brandName = selected.name;
      _modelId = null;
      _modelName = null;
    });
    await context.read<LookupCubit>().getModels(selected.id);
  }

  Future<void> _pickModel(List<VehicleModelLookup> models) async {
    final selected = await _showSearchablePicker<VehicleModelLookup>(
      context,
      title: 'Select Model',
      items: models,
      labelOf: (m) => m.name,
    );
    if (selected == null) return;
    setState(() {
      _modelId = selected.id;
      _modelName = selected.name;
    });
  }

  Future<void> _pickColor(List<LookupModel> colors) async {
    final selected = await _showSearchablePicker<LookupModel>(
      context,
      title: 'Select Color',
      items: colors,
      labelOf: (c) => c.name,
    );
    if (selected == null) return;
    setState(() {
      _colorId = selected.id;
      _colorName = selected.name;
    });
  }

  Future<void> _pickTransmissionType(
    List<LookupModel> transmissionTypes,
  ) async {
    final selected = await _showSearchablePicker<LookupModel>(
      context,
      title: 'Select Transmission',
      items: transmissionTypes,
      labelOf: (t) => t.name,
    );
    if (selected == null) return;
    setState(() {
      _transmissionTypeId = selected.id;
      _transmissionTypeName = selected.name;
    });
  }

  Future<void> _pickYear() async {
    final currentYear = DateTime.now().year;
    final years = List.generate(
      currentYear + 1 - 1970 + 1,
      (i) => currentYear + 1 - i,
    );
    final selectedYear = int.tryParse(_yearController.text);
    var initialIndex = selectedYear == null ? 1 : years.indexOf(selectedYear);
    if (initialIndex < 0) initialIndex = 1;

    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        var tempIndex = initialIndex;
        return SafeArea(
          child: SizedBox(
            height: 260,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, years[tempIndex]),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CupertinoPicker(
                    scrollController: FixedExtentScrollController(
                      initialItem: initialIndex,
                    ),
                    itemExtent: 40,
                    onSelectedItemChanged: (i) => tempIndex = i,
                    children: years
                        .map(
                          (y) => Center(
                            child: Text(
                              '$y',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) setState(() => _yearController.text = '$picked');
  }

  Future<void> _pickVehiclePhoto() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (picked == null || !mounted) return;

    setState(() => _selectedImageFile = File(picked.path));
  }

  void _onSave() {
    if (_isEditMode) {
      _onSaveEdit();
    } else {
      _onSaveCreate();
    }
  }

  void _onSaveEdit() {
    if (_mileageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in the mileage'),
          backgroundColor: Color(0xFFF59E0B),
        ),
      );
      return;
    }

    context.read<VehicleFormCubit>().updateVehicle(
      _editingVehicle!.id,
      UpdateVehicleRequestModel(
        colorId: _colorId,
        transmissionTypeId: _transmissionTypeId,
        mileage: int.tryParse(_mileageController.text.trim()),
      ),
      imageFile: _selectedImageFile,
    );
  }

  void _onSaveCreate() {
    if (_yearController.text.trim().isEmpty ||
        _mileageController.text.trim().isEmpty ||
        _brandId == null ||
        _modelId == null ||
        _transmissionTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please fill brand, model, year, transmission and mileage',
          ),
          backgroundColor: Color(0xFFF59E0B),
        ),
      );
      return;
    }

    final letters = _plateLettersController.text;
    final numbers = _plateNumbersController.text;
    final plateValidationError = _validatePlate(letters, numbers);
    if (plateValidationError != null) {
      setState(() => _plateTouched = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(plateValidationError.replaceAll('\n', ' ')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final l = letters.replaceAll(RegExp(r'\s'), '');
    final n = numbers.replaceAll(RegExp(r'\s'), '');
    final hasPlate = l.isNotEmpty || n.isNotEmpty;
    final plateNumber = hasPlate ? '${l.trim()} ${n.trim()}'.trim() : null;

    context.read<VehicleFormCubit>().createVehicle(
      CreateVehicleRequestModel(
        brandId: _brandId!,
        modelId: _modelId!,
        year: int.tryParse(_yearController.text.trim()) ?? 0,
        plateNumber: plateNumber,
        plateType: hasPlate ? _plateType.apiKey : null,
        colorId: _colorId,
        transmissionTypeId: _transmissionTypeId!,
        mileage: int.tryParse(_mileageController.text.trim()) ?? 0,
      ),
      imageFile: _selectedImageFile,
    );
  }
}

// ── Tappable field that opens a picker (searchable list or year wheel) ─────

// ── Gradient/glow save button with a brief success checkmark ───────────────

class _VehiclePhotoPicker extends StatelessWidget {
  final File? selectedImageFile;
  final String? currentImageUrl;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  const _VehiclePhotoPicker({
    required this.selectedImageFile,
    required this.currentImageUrl,
    required this.onPick,
    required this.onClear,
  });

  bool get _hasPhoto =>
      selectedImageFile != null ||
      (currentImageUrl != null && currentImageUrl!.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(width: 84, height: 84, child: _buildPreview()),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Vehicle photo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'JPEG, PNG or WebP up to 5 MB',
                  style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PhotoActionButton(
                      icon: Icons.photo_library_outlined,
                      label: _hasPhoto ? 'Change' : 'Add photo',
                      onTap: onPick,
                    ),
                    if (selectedImageFile != null)
                      _PhotoActionButton(
                        icon: Icons.close_rounded,
                        label: 'Remove',
                        onTap: onClear,
                        isDestructive: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    if (selectedImageFile != null) {
      return Image.file(selectedImageFile!, fit: BoxFit.cover);
    }

    if (currentImageUrl != null && currentImageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: currentImageUrl!,
        fit: BoxFit.cover,
        memCacheWidth: 800,
        memCacheHeight: 800,
        placeholder: (_, _) => const _PhotoPlaceholder(isLoading: true),
        errorWidget: (_, _, _) => const _PhotoPlaceholder(),
      );
    }

    return const _PhotoPlaceholder();
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  final bool isLoading;

  const _PhotoPlaceholder({this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF111827),
      alignment: Alignment.center,
      child: isLoading
          ? const TireLoadingIndicator(size: 24)
          : const Icon(
              Icons.directions_car_filled_outlined,
              color: Color(0xFF6B7280),
              size: 30,
            ),
    );
  }
}

class _PhotoActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isDestructive;

  const _PhotoActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.glowBlue;
    return PressScale(
      onTap: onTap,
      scaleTo: 0.97,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowSaveButton extends StatelessWidget {
  final String text;
  final bool isLoading;
  final bool isSuccess;
  final VoidCallback? onTap;

  const _GlowSaveButton({
    required this.text,
    required this.isLoading,
    required this.isSuccess,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSuccess
                ? [AppColors.success, const Color(0xFF15803D)]
                : [AppColors.glowBlue, const Color(0xFF1E40AF)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: (isSuccess ? AppColors.success : AppColors.glowBlue)
                  .withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: isSuccess
              ? const Icon(
                  Icons.check_rounded,
                  key: ValueKey('success'),
                  color: Colors.white,
                  size: 26,
                )
              : isLoading
              ? const TireLoadingIndicator(
                  key: ValueKey('loading'),
                  size: 22,
                  color: Colors.white,
                )
              : Text(
                  text,
                  key: const ValueKey('label'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  final String label;
  final String? value;
  final IconData icon;
  final String? placeholder;
  final bool enabled;
  final VoidCallback? onTap;

  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.placeholder,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.98,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.darkBorder.withValues(alpha: enabled ? 1 : 0.4),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: enabled
                  ? const Color(0xFF9CA3AF)
                  : const Color(0xFF4B5563),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: enabled
                          ? const Color(0xFF9CA3AF)
                          : const Color(0xFF4B5563),
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    value ?? placeholder ?? 'Select $label',
                    style: TextStyle(
                      color: value == null
                          ? const Color(0xFF6B7280)
                          : Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: enabled
                  ? const Color(0xFF6B7280)
                  : const Color(0xFF4B5563),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Generic searchable bottom-sheet picker ──────────────────────────────────

Future<T?> _showSearchablePicker<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) labelOf,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppColors.darkCard,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) =>
        _SearchablePickerSheet<T>(title: title, items: items, labelOf: labelOf),
  );
}

class _SearchablePickerSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) labelOf;

  const _SearchablePickerSheet({
    required this.title,
    required this.items,
    required this.labelOf,
  });

  @override
  State<_SearchablePickerSheet<T>> createState() =>
      _SearchablePickerSheetState<T>();
}

class _SearchablePickerSheetState<T> extends State<_SearchablePickerSheet<T>> {
  String _query = '';

  List<T> get _filtered {
    if (_query.isEmpty) return widget.items;
    final q = _query.toLowerCase();
    return widget.items
        .where((item) => widget.labelOf(item).toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                widget.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppTextField(
                autofocus: true,
                hint: 'Search...',
                prefixIcon: const Icon(Icons.search_rounded),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'No matches',
                        style: TextStyle(color: Color(0xFF9CA3AF)),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _filtered.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: AppColors.darkBorder.withValues(alpha: 0.4),
                      ),
                      itemBuilder: (context, index) {
                        final item = _filtered[index];
                        return ListTile(
                          title: Text(
                            widget.labelOf(item),
                            style: const TextStyle(color: Colors.white),
                          ),
                          onTap: () => Navigator.pop(context, item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dark-themed DropdownMenu wrapper ────────────────────────────────────────

// Brand, model, year and plate can't be changed via the update API once a
// vehicle exists, so edit mode shows them read-only instead of as editable
// fields the user could mistake for changeable.
class _ImmutableVehicleSummary extends StatelessWidget {
  final VehicleModel vehicle;

  const _ImmutableVehicleSummary({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final name = '${vehicle.brandName ?? ''} ${vehicle.modelName ?? ''}'.trim();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? 'Vehicle' : name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  vehicle.plateNumber != null
                      ? '${vehicle.year} — ${vehicle.plateNumber}'
                      : '${vehicle.year}',
                  style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Tooltip(
            message:
                "Brand, model, year and plate can't be changed "
                'after a vehicle is added.',
            child: Icon(
              Icons.lock_outline_rounded,
              color: Color(0xFF6B7280),
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkDropdownMenu<T> extends StatelessWidget {
  final String label;
  final List<DropdownMenuEntry<T>> items;
  final T? initialValue;
  final bool enabled;
  final ValueChanged<T?> onSelected;

  const _DarkDropdownMenu({
    required this.label,
    required this.items,
    required this.onSelected,
    this.initialValue,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      expandedInsets: EdgeInsets.zero,
      enabled: enabled,
      label: Text(label),
      initialSelection: initialValue,
      menuStyle: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.darkCard),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: AppColors.darkCard,
        filled: true,
        labelStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.glowBlue, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.darkBorder.withValues(alpha: 0.4),
          ),
        ),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 15),
      dropdownMenuEntries: items,
      onSelected: onSelected,
    );
  }
}

// ── Plate section ───────────────────────────────────────────────────────────

class _PlateSection extends StatelessWidget {
  final EgyptianPlateType plateType;
  final TextEditingController lettersController;
  final TextEditingController numbersController;
  final String? errorText;
  final ValueChanged<EgyptianPlateType> onTypeChanged;
  final VoidCallback onChanged;

  const _PlateSection({
    required this.plateType,
    required this.lettersController,
    required this.numbersController,
    required this.errorText,
    required this.onTypeChanged,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final letters = lettersController.text.replaceAll(RegExp(r'\s'), '');
    final numbers = numbersController.text.replaceAll(RegExp(r'\s'), '');
    final hasContent = letters.isNotEmpty || numbers.isNotEmpty;
    final hasError = errorText != null;
    final isValid = hasContent && !hasError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ─────────────────────────────────────────────────
        Row(
          children: [
            const Text(
              'License Plate',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: const Text(
                'Optional',
                style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Formats: 1–3 letters + 1–4 digits  (e.g. سجط ١٢٣٤)',
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 11),
        ),
        const SizedBox(height: 12),

        // ── Two-field input ───────────────────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _PlateField(
                controller: numbersController,
                hintLine1: '1234',
                hintLine2: 'Numbers',
                inputFormatters: [
                  FilteringTextInputFormatter.allow(_digitInputRegex),
                  _ArabicIndicDigitsFormatter(),
                  const _MaxPlateCharsFormatter(maxChars: 4),
                ],
                hasError: hasError && numbers.isEmpty,
                onChanged: onChanged,
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              width: 2,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.darkBorder,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            Expanded(
              child: _PlateField(
                controller: lettersController,
                hintLine1: 'سجط',
                hintLine2: 'Letters',
                textDirection: TextDirection.rtl,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(_letterInputRegex),
                  const _MaxPlateCharsFormatter(maxChars: 3),
                ],
                hasError: hasError && letters.isEmpty,
                onChanged: onChanged,
              ),
            ),
          ],
        ),

        // ── Validation feedback ────────────────────────────────────
        const SizedBox(height: 8),
        if (hasError)
          _PlateError(text: errorText!)
        else if (isValid)
          const _PlateValid()
        else
          const Text(
            'Leave both fields blank to skip adding a plate.',
            style: TextStyle(color: Color(0xFF6B7280), fontSize: 12),
          ),

        // ── Live preview ───────────────────────────────────────────
        if (isValid) ...[
          const SizedBox(height: 20),
          Center(
            child: EgyptianPlateWidget(
              letters: letters,
              numbers: numbers,
              type: plateType,
              width: 260,
            ),
          ),
        ],
      ],
    );
  }
}

// Converts any ASCII digit (0-9) the user types to its Arabic-Indic
// equivalent (٠-٩), so the plate number field — and therefore the plate
// preview and the saved value — always display Arabic-Indic digits
// regardless of which digit system was typed with.
class _ArabicIndicDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = newValue.text.replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x30 + 0x0660),
    );
    return normalized == newValue.text
        ? newValue
        : newValue.copyWith(text: normalized);
  }
}

class _MaxPlateCharsFormatter extends TextInputFormatter {
  final int maxChars;
  const _MaxPlateCharsFormatter({required this.maxChars});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final nonSpace = newValue.text.replaceAll(RegExp(r'\s'), '');
    if (nonSpace.length > maxChars) return oldValue;
    return newValue;
  }
}

class _PlateField extends StatelessWidget {
  final TextEditingController controller;
  final String hintLine1;
  final String hintLine2;
  final TextDirection textDirection;
  final List<TextInputFormatter> inputFormatters;
  final bool hasError;
  final VoidCallback onChanged;

  const _PlateField({
    required this.controller,
    required this.hintLine1,
    required this.hintLine2,
    this.textDirection = TextDirection.ltr,
    required this.inputFormatters,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError ? AppColors.error : AppColors.darkBorder,
          width: hasError ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        textDirection: textDirection,
        textAlign: TextAlign.center,
        inputFormatters: inputFormatters,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: 3,
        ),
        decoration: InputDecoration(
          hintText: '$hintLine1\n$hintLine2',
          hintTextDirection: textDirection,
          hintStyle: const TextStyle(
            color: Color(0xFF4B5563),
            fontSize: 13,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
            height: 1.7,
          ),
          hintMaxLines: 2,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
        onChanged: (_) => onChanged(),
      ),
    );
  }
}

class _PlateError extends StatelessWidget {
  final String text;
  const _PlateError({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlateValid extends StatelessWidget {
  const _PlateValid();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          color: AppColors.success,
          size: 15,
        ),
        SizedBox(width: 6),
        Text(
          'Valid plate format',
          style: TextStyle(
            color: AppColors.success,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

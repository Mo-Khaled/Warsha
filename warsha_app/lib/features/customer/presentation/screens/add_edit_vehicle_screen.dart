import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:share_plus/share_plus.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/color_swatch.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_dropdown_menu.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/egyptian_plate_widget.dart';
import 'package:warsha_app/core/widgets/loaders/tire_loading_indicator.dart';
import 'package:warsha_app/core/widgets/vehicle_image_fallback.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/vehicle/data/models/create_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/update_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_form_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

// Reformats digits with thousands separators as the user types (e.g.
// "50000" -> "50,000"), so a long mileage value stays easy to read.
class _ThousandsSeparatorFormatter extends TextInputFormatter {
  static final _format = NumberFormat('#,##0');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) return newValue.copyWith(text: '');

    final formatted = _format.format(int.parse(digitsOnly));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// Regex: any Arabic letter and spaces (Arabic Unicode block, U+0621–U+064A)
final _letterInputRegex = RegExp(r'[\sء-ي]');
// Regex: Western + Eastern Arabic digits and spaces
final _digitInputRegex = RegExp(r'[\s\d٠١٢٣٤٥٦٧٨٩]');

// Returns null if valid, an error message otherwise.
// Both fields empty → null (plate is optional).
String? _validatePlate(S l10n, String letters, String numbers) {
  final l = letters.replaceAll(RegExp(r'\s'), '');
  final n = numbers.replaceAll(RegExp(r'\s'), '');

  if (l.isEmpty && n.isEmpty) return null;

  if (l.isEmpty) return l10n.plateLetterRequired;
  if (n.isEmpty) return l10n.plateNumberRequired;

  if (l.length > 3) {
    return l10n.plateTooManyLetters;
  }
  if (n.length > 4) {
    return l10n.plateTooManyDigits;
  }

  if (!RegExp(r'^[\d٠١٢٣٤٥٦٧٨٩]+$').hasMatch(n)) {
    return l10n.plateDigitsOnly;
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

  String? _brandId;
  String? _brandName;
  String? _modelId;
  String? _modelName;
  String? _colorId;
  String? _colorName;
  String? _transmissionTypeId;
  String? _transmissionTypeName;
  EgyptianPlateType _plateType = EgyptianPlateType.private;

  // Show plate errors only after user has touched a plate field
  bool _plateTouched = false;

  // Set once from the route's `extra` on first didChangeDependencies. A
  // non-null value means this screen is editing that vehicle rather than
  // creating a new one.
  VehicleModel? _editingVehicle;
  bool _prefilled = false;
  bool _saveSucceeded = false;
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedPhotoFile;
  bool _removeExistingPhoto = false;

  bool get _isEditMode => _editingVehicle != null;

  // A plate can be entered at creation, or added later from Edit — but only
  // while the vehicle has none yet. Once a plate is set it's permanent
  // (enforced server-side too), so edit mode shows it read-only instead.
  bool get _canAddPlate => !_isEditMode || _editingVehicle!.plateNumber == null;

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
      _mileageController.text = NumberFormat('#,##0').format(extra.mileage);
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

  int? get _enteredMileage =>
      int.tryParse(_mileageController.text.replaceAll(RegExp(r'[^\d]'), ''));

  String? get _plateError => _plateTouched
      ? _validatePlate(
          S.of(context)!,
          _plateLettersController.text,
          _plateNumbersController.text,
        )
      : null;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final lookupState = context.watch<LookupCubit>().state;
    final selectedModels = _brandId == null
        ? const <VehicleModelLookup>[]
        : lookupState.modelsFor(_brandId!);

    return BlocListener<VehicleFormCubit, VehicleFormState>(
      listener: (context, state) {
        if (state is VehicleFormSuccess) {
          if (state.warningMessage != null) {
            setState(() => _editingVehicle = state.vehicle);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.warningMessage!),
                backgroundColor: context.appColors.amber,
                action: _selectedPhotoFile == null
                    ? null
                    : SnackBarAction(
                        label: S.of(context)!.retry,
                        onPressed: () => context
                            .read<VehicleFormCubit>()
                            .retryPhoto(state.vehicle, _selectedPhotoFile!),
                      ),
              ),
            );
            return;
          }
          final router = GoRouter.of(context);
          setState(() => _saveSucceeded = true);
          Future.delayed(Duration(milliseconds: 650), () {
            if (mounted) router.pop(state.vehicle);
          });
        } else if (state is VehicleFormError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: context.appColors.error,
            ),
          );
        }
      },
      child: DarkScaffold(
        title: _isEditMode ? l10n.editVehicle : l10n.addVehicle,
        actions: [
          IconButton(
            icon: Icon(
              Icons.ios_share_rounded,
              color: context.appColors.glowBlue,
              size: 22,
            ),
            onPressed: () => _shareVehicle(l10n),
          ),
        ],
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
                selectedImageFile: _selectedPhotoFile,
                currentImageUrl: _removeExistingPhoto
                    ? null
                    : _editingVehicle?.imageUrl,
                onPick: _showPhotoSourcePicker,
                onRemove:
                    _selectedPhotoFile != null ||
                        (!_removeExistingPhoto &&
                            _editingVehicle?.imageUrl != null)
                    ? _removePhoto
                    : null,
              ),
              const SizedBox(height: 20),
              if (!_isEditMode) ...[
                _PickerField(
                  label: l10n.brand,
                  value: _brandName,
                  icon: Icons.directions_car_filled_outlined,
                  onTap: () => _pickBrand(lookupState.brands),
                ),
                const SizedBox(height: 16),
                _PickerField(
                  label: l10n.model,
                  value: _modelName,
                  icon: Icons.directions_car_outlined,
                  enabled: selectedModels.isNotEmpty,
                  placeholder: _brandId == null
                      ? l10n.selectBrandFirst
                      : l10n.selectItem(l10n.model),
                  onTap: selectedModels.isEmpty
                      ? null
                      : () => _pickModel(selectedModels),
                ),
                const SizedBox(height: 16),
                _PickerField(
                  label: l10n.year,
                  value: _yearController.text.isEmpty
                      ? null
                      : _yearController.text,
                  icon: Icons.calendar_today_outlined,
                  onTap: _pickYear,
                ),
                const SizedBox(height: 16),
              ],
              AppTextField(
                controller: _mileageController,
                label: l10n.mileage,
                hint: l10n.currentMileageHint,
                keyboardType: TextInputType.number,
                inputFormatters: [_ThousandsSeparatorFormatter()],
              ),
              const SizedBox(height: 16),
              _PickerField(
                label: l10n.color,
                value: _colorName,
                icon: Icons.palette_outlined,
                onTap: () => _pickColor(lookupState.colors),
              ),
              const SizedBox(height: 16),
              _PickerField(
                label: l10n.transmissionType,
                value: _transmissionTypeName,
                icon: Icons.settings_outlined,
                enabled: lookupState.transmissionTypes.isNotEmpty,
                placeholder: lookupState.transmissionTypes.isEmpty
                    ? l10n.loading
                    : l10n.selectItem(l10n.transmissionType),
                onTap: lookupState.transmissionTypes.isEmpty
                    ? null
                    : () =>
                          _pickTransmissionType(lookupState.transmissionTypes),
              ),
              const SizedBox(height: 24),

              if (_canAddPlate) ...[
                // ── Plate Type dropdown ─────────────────────────────
                DarkDropdownMenu<EgyptianPlateType>(
                  label: l10n.plateTypeLabel,
                  items: EgyptianPlateType.values
                      .map(
                        (t) =>
                            DropdownMenuEntry(value: t, label: t.label(l10n)),
                      )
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
                    text: _isEditMode ? l10n.saveChanges : l10n.saveVehicle,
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
    final l10n = S.of(context)!;
    final selected = await _showSearchablePicker<LookupModel>(
      context,
      title: l10n.selectItem(l10n.brand),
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
    final l10n = S.of(context)!;
    final selected = await _showSearchablePicker<VehicleModelLookup>(
      context,
      title: l10n.selectItem(l10n.model),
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
    final l10n = S.of(context)!;
    final selected = await _showSearchablePicker<LookupModel>(
      context,
      title: l10n.selectItem(l10n.color),
      items: colors,
      labelOf: (c) => c.name,
      leadingOf: (c) {
        // Falls back to a neutral gray dot when the lookup has no hex value
        // set yet, so the row still reads as "this is a color" instead of
        // silently dropping the swatch.
        final swatch =
            parseHexColor(c.hexValue) ?? context.appColors.textTertiary;
        return Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: swatch,
            shape: BoxShape.circle,
            border: Border.all(
              color: context.appColors.textPrimary.withValues(alpha: 0.15),
            ),
          ),
        );
      },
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
    final l10n = S.of(context)!;
    final selected = await _showSearchablePicker<LookupModel>(
      context,
      title: l10n.selectItem(l10n.transmissionType),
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
      backgroundColor: context.appColors.card,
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
                  padding: EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, years[tempIndex]),
                        child: Text(S.of(context)!.done),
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
                              style: TextStyle(
                                color: context.appColors.textPrimary,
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

  Future<void> _showPhotoSourcePicker() async {
    final l10n = S.of(context)!;
    final source = Platform.isIOS
        ? await showCupertinoModalPopup<_VehiclePhotoSource>(
            context: context,
            builder: (context) => CupertinoActionSheet(
              title: Text(l10n.vehiclePhotoLabel),
              actions: [
                CupertinoActionSheetAction(
                  onPressed: () =>
                      Navigator.pop(context, _VehiclePhotoSource.photos),
                  child: Text(l10n.photoSourcePhotos),
                ),
                CupertinoActionSheetAction(
                  onPressed: () =>
                      Navigator.pop(context, _VehiclePhotoSource.files),
                  child: Text(l10n.photoSourceFiles),
                ),
                CupertinoActionSheetAction(
                  onPressed: () =>
                      Navigator.pop(context, _VehiclePhotoSource.camera),
                  child: Text(l10n.photoSourceCamera),
                ),
              ],
              cancelButton: CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
            ),
          )
        : await showModalBottomSheet<_VehiclePhotoSource>(
            context: context,
            backgroundColor: context.appColors.card,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PhotoSourceTile(
                    icon: Icons.photo_library_outlined,
                    label: l10n.photoSourcePhotos,
                    onTap: () =>
                        Navigator.pop(context, _VehiclePhotoSource.photos),
                  ),
                  _PhotoSourceTile(
                    icon: Icons.folder_outlined,
                    label: l10n.photoSourceFiles,
                    onTap: () =>
                        Navigator.pop(context, _VehiclePhotoSource.files),
                  ),
                  _PhotoSourceTile(
                    icon: Icons.camera_alt_outlined,
                    label: l10n.photoSourceCamera,
                    onTap: () =>
                        Navigator.pop(context, _VehiclePhotoSource.camera),
                  ),
                ],
              ),
            ),
          );
    if (source == null || !mounted) return;

    try {
      final File? file;
      switch (source) {
        case _VehiclePhotoSource.photos:
          final image = await _imagePicker.pickImage(
            source: ImageSource.gallery,
            imageQuality: 85,
            maxWidth: 1600,
          );
          file = image == null ? null : File(image.path);
          break;
        case _VehiclePhotoSource.camera:
          final image = await _imagePicker.pickImage(
            source: ImageSource.camera,
            imageQuality: 85,
            maxWidth: 1600,
          );
          file = image == null ? null : File(image.path);
          break;
        case _VehiclePhotoSource.files:
          final result = await FilePicker.pickFiles(
            type: FileType.custom,
            allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
          );
          final path = result == null || result.files.isEmpty
              ? null
              : result.files.first.path;
          file = path == null ? null : File(path);
          break;
      }
      if (file == null || !mounted) return;
      setState(() {
        _selectedPhotoFile = file;
        _removeExistingPhoto = false;
      });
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

  void _removePhoto() {
    setState(() {
      if (_selectedPhotoFile != null) {
        _selectedPhotoFile = null;
      } else {
        _removeExistingPhoto = true;
      }
    });
  }

  void _onSave() {
    if (_isEditMode) {
      _onSaveEdit();
    } else {
      _onSaveCreate();
    }
  }

  Future<void> _shareVehicle(S l10n) async {
    final year = _yearController.text.trim();
    final title = [
      _brandName,
      _modelName,
      if (year.isNotEmpty) '($year)',
    ].where((p) => p != null && p.isNotEmpty).join(' ');

    final plateLetters = _plateLettersController.text.trim();
    final plateNumbers = _plateNumbersController.text.trim();
    final plateLine = plateLetters.isNotEmpty && plateNumbers.isNotEmpty
        ? '\n$plateLetters $plateNumbers'
        : '';

    final intro = [
      l10n.shareVehicleIntro,
      if (title.isNotEmpty) title else l10n.vehicle,
    ].join('\n');
    final text = '$intro$plateLine\nhttps://warshaeg.app';

    await SharePlus.instance.share(ShareParams(text: text));
  }

  // Validates and builds the plate section's letters/numbers into the API's
  // plate representation. Returns null (after showing the validation error)
  // if what's entered doesn't parse; returns empty plate fields if the
  // section was left blank, since a plate is optional.
  ({String? plateNumber, String? plateType})? _buildPlateFields() {
    final l10n = S.of(context)!;
    final letters = _plateLettersController.text;
    final numbers = _plateNumbersController.text;
    final plateValidationError = _validatePlate(l10n, letters, numbers);
    if (plateValidationError != null) {
      setState(() => _plateTouched = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(plateValidationError.replaceAll('\n', ' ')),
          backgroundColor: context.appColors.error,
        ),
      );
      return null;
    }

    final l = letters.replaceAll(RegExp(r'\s'), '');
    final n = numbers.replaceAll(RegExp(r'\s'), '');
    final hasPlate = l.isNotEmpty || n.isNotEmpty;
    return (
      plateNumber: hasPlate ? '${l.trim()} ${n.trim()}'.trim() : null,
      plateType: hasPlate ? _plateType.apiKey : null,
    );
  }

  void _onSaveEdit() {
    final l10n = S.of(context)!;
    final mileage = _enteredMileage;
    if (mileage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pleaseEnterCurrentMileage),
          backgroundColor: context.appColors.amber,
        ),
      );
      return;
    }

    String? plateNumber;
    if (_canAddPlate) {
      final plate = _buildPlateFields();
      if (plate == null) return;
      plateNumber = plate.plateNumber;
    }

    context.read<VehicleFormCubit>().updateVehicle(
      _editingVehicle!.id,
      UpdateVehicleRequestModel(
        colorId: _colorId,
        transmissionTypeId: _transmissionTypeId,
        mileage: mileage,
        plateNumber: plateNumber,
      ),
      imageFile: _selectedPhotoFile,
      removePhoto: _removeExistingPhoto,
    );
  }

  void _onSaveCreate() {
    final l10n = S.of(context)!;
    final mileage = _enteredMileage;
    if (_yearController.text.trim().isEmpty ||
        _brandId == null ||
        _modelId == null ||
        _transmissionTypeId == null ||
        mileage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.fillVehicleRequiredFields),
          backgroundColor: context.appColors.amber,
        ),
      );
      return;
    }

    final plate = _buildPlateFields();
    if (plate == null) return;

    context.read<VehicleFormCubit>().createVehicle(
      CreateVehicleRequestModel(
        brandId: _brandId!,
        modelId: _modelId!,
        year: int.tryParse(_yearController.text.trim()) ?? 0,
        plateNumber: plate.plateNumber,
        plateType: plate.plateType,
        colorId: _colorId,
        transmissionTypeId: _transmissionTypeId!,
        mileage: mileage,
      ),
      imageFile: _selectedPhotoFile,
    );
  }
}

// ── Tappable field that opens a picker (searchable list or year wheel) ─────

// ── Gradient/glow save button with a brief success checkmark ───────────────

enum _VehiclePhotoSource { photos, files, camera }

class _VehiclePhotoPicker extends StatelessWidget {
  final File? selectedImageFile;
  final String? currentImageUrl;
  final VoidCallback onPick;
  final VoidCallback? onRemove;

  const _VehiclePhotoPicker({
    required this.selectedImageFile,
    required this.currentImageUrl,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.appColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(width: 84, height: 84, child: _buildPreview()),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.of(context)!.vehiclePhotoLabel,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  S.of(context)!.vehiclePhotoHint,
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PhotoActionButton(
                      icon: Icons.photo_camera_back_outlined,
                      label: _hasPhoto ? l10n.changePhoto : l10n.addPhoto,
                      onTap: onPick,
                    ),
                    if (onRemove != null)
                      _PhotoActionButton(
                        icon: Icons.delete_outline_rounded,
                        label: l10n.removePhoto,
                        onTap: onRemove!,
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

  bool get _hasPhoto =>
      selectedImageFile != null ||
      (currentImageUrl != null && currentImageUrl!.isNotEmpty);

  Widget _buildPreview() {
    if (selectedImageFile != null) {
      return Image.file(selectedImageFile!, fit: BoxFit.cover);
    }
    if (currentImageUrl != null && currentImageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: currentImageUrl!,
        fit: BoxFit.cover,
        memCacheWidth: 800,
        placeholder: (_, _) => const TireLoadingIndicator(size: 24),
        errorWidget: (_, _, _) => const VehicleImageFallback(iconSize: 30),
      );
    }

    return VehicleImageFallback(iconSize: 30);
  }
}

class _PhotoSourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PhotoSourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: context.appColors.glowBlue),
    title: Text(
      label,
      style: TextStyle(
        color: context.appColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
    onTap: onTap,
  );
}

class _PhotoActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _PhotoActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? context.appColors.error
        : context.appColors.glowBlue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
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
        duration: Duration(milliseconds: 250),
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSuccess
                ? [context.appColors.success, Color(0xFF15803D)]
                : [context.appColors.glowBlue, Color(0xFF1E40AF)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color:
                  (isSuccess
                          ? context.appColors.success
                          : context.appColors.glowBlue)
                      .withValues(alpha: 0.4),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: 200),
          child: isSuccess
              ? Icon(
                  Icons.check_rounded,
                  key: ValueKey('success'),
                  color: context.appColors.textPrimary,
                  size: 26,
                )
              : isLoading
              ? TireLoadingIndicator(
                  key: ValueKey('loading'),
                  size: 22,
                  color: context.appColors.textPrimary,
                )
              : Text(
                  text,
                  key: ValueKey('label'),
                  style: TextStyle(
                    color: context.appColors.textPrimary,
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
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: context.appColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.appColors.border.withValues(
              alpha: enabled ? 1 : 0.4,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: enabled
                  ? context.appColors.textMuted
                  : context.appColors.textDisabled,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: enabled
                          ? context.appColors.textMuted
                          : context.appColors.textDisabled,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    value ?? placeholder ?? S.of(context)!.selectItem(label),
                    style: TextStyle(
                      color: value == null
                          ? context.appColors.textTertiary
                          : context.appColors.textPrimary,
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
                  ? context.appColors.textTertiary
                  : context.appColors.textDisabled,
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
  Widget? Function(T)? leadingOf,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: context.appColors.card,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _SearchablePickerSheet<T>(
      title: title,
      items: items,
      labelOf: labelOf,
      leadingOf: leadingOf,
    ),
  );
}

class _SearchablePickerSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final String Function(T) labelOf;
  final Widget? Function(T)? leadingOf;

  const _SearchablePickerSheet({
    required this.title,
    required this.items,
    required this.labelOf,
    this.leadingOf,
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
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                widget.title,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: AppTextField(
                autofocus: true,
                hint: S.of(context)!.search,
                prefixIcon: Icon(Icons.search_rounded),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            SizedBox(height: 8),
            Expanded(
              child: _filtered.isEmpty
                  ? Center(
                      child: Text(
                        S.of(context)!.noMatches,
                        style: TextStyle(color: context.appColors.textMuted),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      itemCount: _filtered.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: context.appColors.border.withValues(alpha: 0.4),
                      ),
                      itemBuilder: (context, index) {
                        final item = _filtered[index];
                        return ListTile(
                          leading: widget.leadingOf?.call(item),
                          title: Text(
                            widget.labelOf(item),
                            style: TextStyle(
                              color: context.appColors.textPrimary,
                            ),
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
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? S.of(context)!.vehicle : name,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  vehicle.plateNumber != null
                      ? '${vehicle.year} — ${vehicle.plateNumber}'
                      : '${vehicle.year}',
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Tooltip(
            message: S.of(context)!.immutableVehicleFieldsTooltip,
            child: Icon(
              Icons.lock_outline_rounded,
              color: context.appColors.textTertiary,
              size: 18,
            ),
          ),
        ],
      ),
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
            Text(
              S.of(context)!.licensePlateLabel,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.appColors.card,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: context.appColors.border),
              ),
              child: Text(
                S.of(context)!.optionalLabel,
                style: TextStyle(
                  color: context.appColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4),
        Text(
          S.of(context)!.plateFormatHint,
          style: TextStyle(color: context.appColors.textTertiary, fontSize: 11),
        ),
        SizedBox(height: 12),

        // ── Two-field input ───────────────────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _PlateField(
                controller: numbersController,
                hintLine1: '1234',
                hintLine2: S.of(context)!.plateNumbersHintWord,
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
              margin: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              width: 2,
              height: 56,
              decoration: BoxDecoration(
                color: context.appColors.border,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            Expanded(
              child: _PlateField(
                controller: lettersController,
                hintLine1: 'سجط',
                hintLine2: S.of(context)!.plateLettersHintWord,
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
        SizedBox(height: 8),
        if (hasError)
          _PlateError(text: errorText!)
        else if (isValid)
          const _PlateValid()
        else
          Text(
            S.of(context)!.plateSkipHint,
            style: TextStyle(
              color: context.appColors.textTertiary,
              fontSize: 12,
            ),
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
      duration: Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: context.appColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError ? context.appColors.error : context.appColors.border,
          width: hasError ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        textDirection: textDirection,
        textAlign: TextAlign.center,
        inputFormatters: inputFormatters,
        style: TextStyle(
          color: context.appColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: 3,
        ),
        decoration: InputDecoration(
          hintText: '$hintLine1\n$hintLine2',
          hintTextDirection: textDirection,
          hintStyle: TextStyle(
            color: context.appColors.textDisabled,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
            height: 1.7,
          ),
          hintMaxLines: 2,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.appColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: context.appColors.error.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: context.appColors.error,
            size: 16,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: context.appColors.error, fontSize: 12),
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
    return Row(
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          color: context.appColors.success,
          size: 15,
        ),
        SizedBox(width: 6),
        Text(
          S.of(context)!.validPlateFormat,
          style: TextStyle(
            color: context.appColors.success,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

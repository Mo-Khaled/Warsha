import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/egyptian_plate_widget.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/vehicle/data/models/create_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_form_cubit.dart';

// Valid Arabic letters used on Egyptian license plates
const _validPlateLetters = 'أبجدرسصطعفقلمنهوي';
// Regex: Arabic plate letters and spaces
final _letterInputRegex = RegExp(r'[\sأبجدرسصطعفقلمنهوي]');
// Regex: Western + Eastern Arabic digits and spaces
final _digitInputRegex = RegExp(r'[\s\d٠١٢٣٤٥٦٧٨٩]');

// Returns null if valid, an error message otherwise.
// Both fields empty → null (plate is optional).
String? _validatePlate(String letters, String numbers) {
  final l = letters.replaceAll(RegExp(r'\s'), '');
  final n = numbers.replaceAll(RegExp(r'\s'), '');

  if (l.isEmpty && n.isEmpty) return null;

  if (l.isEmpty) return 'Enter the Arabic letters for the plate (e.g. سجط)';
  if (n.isEmpty) return 'Enter the plate number digits (e.g. 2594)';

  if (l.length > 3) {
    return 'Too many letters — max 3\n(Cairo: 3 letters, Giza: 2 letters, etc.)';
  }
  if (n.length > 4) {
    return 'Too many digits — max 4\n(e.g. 2594 or ٢٥٩٤)';
  }

  for (final char in l.characters) {
    if (!_validPlateLetters.contains(char)) {
      return 'Invalid letter "$char"\n'
          'Use only: أ ب ج د ر س ص ط ع ف ق ل م ن هـ و ي';
    }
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

  String? _brandId;
  String? _modelId;
  String? _colorId;
  String? _fuelTypeId;
  String? _transmissionTypeId;
  EgyptianPlateType _plateType = EgyptianPlateType.private;
  List<VehicleModelLookup> _models = [];

  // Show plate errors only after user has touched a plate field
  bool _plateTouched = false;

  @override
  void initState() {
    super.initState();
    context.read<LookupCubit>().loadAll();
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

    return BlocListener<VehicleFormCubit, VehicleFormState>(
      listener: (context, state) {
        if (state is VehicleFormSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vehicle saved'),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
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
        title: 'Add Vehicle',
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
              _DarkDropdownMenu<String>(
                label: 'Brand',
                items: lookupState.brands
                    .map((e) => DropdownMenuEntry(value: e.id, label: e.name))
                    .toList(),
                initialValue: _brandId,
                onSelected: (id) async {
                  setState(() {
                    _brandId = id;
                    _modelId = null;
                    _models = [];
                  });
                  if (id != null) {
                    final models =
                        await context.read<LookupCubit>().getModels(id);
                    if (mounted) setState(() => _models = models);
                  }
                },
              ),
              const SizedBox(height: 16),
              _DarkDropdownMenu<String>(
                label: 'Model',
                items: _models
                    .map((e) => DropdownMenuEntry(value: e.id, label: e.name))
                    .toList(),
                initialValue: _modelId,
                enabled: _models.isNotEmpty,
                onSelected: (id) => setState(() => _modelId = id),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _yearController,
                label: 'Year',
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              const SizedBox(height: 16),
              _DarkDropdownMenu<String>(
                label: 'Color',
                items: lookupState.colors
                    .map((e) => DropdownMenuEntry(value: e.id, label: e.name))
                    .toList(),
                initialValue: _colorId,
                onSelected: (id) => setState(() => _colorId = id),
              ),
              const SizedBox(height: 16),
              _DarkDropdownMenu<String>(
                label: 'Fuel Type',
                items: lookupState.fuelTypes
                    .map((e) => DropdownMenuEntry(value: e.id, label: e.name))
                    .toList(),
                initialValue: _fuelTypeId,
                onSelected: (id) => setState(() => _fuelTypeId = id),
              ),
              const SizedBox(height: 16),
              _DarkDropdownMenu<String>(
                label: 'Transmission',
                items: lookupState.transmissionTypes
                    .map((e) => DropdownMenuEntry(value: e.id, label: e.name))
                    .toList(),
                initialValue: _transmissionTypeId,
                onSelected: (id) => setState(() => _transmissionTypeId = id),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _mileageController,
                label: 'Mileage (km)',
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.speed_outlined),
              ),
              const SizedBox(height: 24),

              // ── Plate Type dropdown ───────────────────────────────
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

              // ── Egyptian Plate Section ────────────────────────────
              _PlateSection(
                plateType: _plateType,
                lettersController: _plateLettersController,
                numbersController: _plateNumbersController,
                errorText: _plateError,
                onTypeChanged: (t) => setState(() => _plateType = t),
                onChanged: () => setState(() => _plateTouched = true),
              ),
              const SizedBox(height: 32),

              BlocBuilder<VehicleFormCubit, VehicleFormState>(
                builder: (context, state) {
                  return AppButton(
                    text: 'Save Vehicle',
                    onPressed:
                        state is VehicleFormSubmitting ? null : _onSave,
                    isLoading: state is VehicleFormSubmitting,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSave() {
    if (_yearController.text.trim().isEmpty ||
        _mileageController.text.trim().isEmpty ||
        _brandId == null ||
        _modelId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill brand, model, year and mileage'),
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
            fuelTypeId: _fuelTypeId,
            transmissionTypeId: _transmissionTypeId,
            mileage: int.tryParse(_mileageController.text.trim()) ?? 0,
          ),
        );
  }
}

// ── Dark-themed DropdownMenu wrapper ────────────────────────────────────────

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
          borderSide: BorderSide(color: AppColors.darkBorder.withValues(alpha: 0.4)),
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
                  _MaxPlateCharsFormatter(maxChars: 4),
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
                  _MaxPlateCharsFormatter(maxChars: 3),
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
          const Icon(Icons.error_outline_rounded,
              color: AppColors.error, size: 16),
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
        Icon(Icons.check_circle_outline_rounded,
            color: AppColors.success, size: 15),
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

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/loaders/wrench_gear_loading_indicator.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/features/booking/data/models/create_booking_request_model.dart';
import 'package:warsha_app/features/booking/presentation/bloc/create_booking_cubit.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/data/repositories/vehicle_repository.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/features/workshop/data/repositories/workshop_repository.dart';
import 'package:warsha_app/injection_container.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class CreateBookingScreen extends StatefulWidget {
  const CreateBookingScreen({super.key});

  @override
  State<CreateBookingScreen> createState() => _CreateBookingScreenState();
}

class _CreateBookingScreenState extends State<CreateBookingScreen> {
  final _notesController = TextEditingController();
  String? _vehicleId;
  String? _serviceId;
  String? _serviceName;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  List<VehicleModel> _vehicles = [];

  String? _selectedWorkshopId;
  List<WorkshopModel> _recommendedWorkshops = [];
  bool _loadingWorkshops = false;

  @override
  void initState() {
    super.initState();
    context.read<LookupCubit>().loadAll();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    final result = await sl<VehicleRepository>().getVehicles();
    if (!mounted) return;
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${S.of(context)!.failedToLoadVehicles}: ${failure.message}',
          ),
          backgroundColor: AppColors.error,
        ),
      ),
      (vehicles) => setState(() => _vehicles = vehicles),
    );
  }

  Future<void> _loadRecommendedWorkshops(String serviceName) async {
    setState(() {
      _loadingWorkshops = true;
      _recommendedWorkshops = [];
      _selectedWorkshopId = null;
    });
    final result = await sl<WorkshopRepository>().searchWorkshops(query: null);
    if (!mounted) return;
    result.fold((_) => setState(() => _loadingWorkshops = false), (workshops) {
      final filtered = workshops.where((w) {
        if (w.approvalStatus.toUpperCase() != 'APPROVED') return false;
        final svcs = w.services;
        if (svcs == null || svcs.isEmpty) return true;
        return svcs.any(
          (s) =>
              s.toLowerCase().contains(serviceName.toLowerCase()) ||
              serviceName.toLowerCase().contains(s.toLowerCase()),
        );
      }).toList()..sort((a, b) => b.ratingAverage.compareTo(a.ratingAverage));
      setState(() {
        _recommendedWorkshops = filtered.take(4).toList();
        _loadingWorkshops = false;
      });
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final passedWorkshopId = GoRouterState.of(context).extra as String?;
    final lookupState = context.watch<LookupCubit>().state;
    final needsWorkshopPicker = passedWorkshopId == null;

    return BlocListener<CreateBookingCubit, CreateBookingState>(
      listener: (context, state) {
        if (state is CreateBookingSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Booking created!'),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        } else if (state is CreateBookingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Stack(
        children: [
          DarkScaffold(
            title: l10n.bookAService,
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Vehicle picker
                  _DarkDropdownMenu<String>(
                    label: l10n.selectVehicle,
                    items: _vehicles
                        .map(
                          (v) => DropdownMenuEntry(
                            value: v.id,
                            label:
                                '${v.brandName ?? ''} ${v.modelName ?? ''} (${v.year})',
                          ),
                        )
                        .toList(),
                    onSelected: (id) => setState(() => _vehicleId = id),
                  ),
                  const SizedBox(height: 16),

                  // Service picker
                  _DarkDropdownMenu<String>(
                    label: l10n.selectService,
                    items: lookupState.services
                        .map(
                          (s) => DropdownMenuEntry(value: s.id, label: s.name),
                        )
                        .toList(),
                    onSelected: (id) {
                      if (id == null) return;
                      final service = lookupState.services.firstWhere(
                        (s) => s.id == id,
                      );
                      setState(() {
                        _serviceId = id;
                        _serviceName = service.name;
                      });
                      if (needsWorkshopPicker) {
                        _loadRecommendedWorkshops(service.name);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Workshop picker (shown only when arriving without a preset workshopId)
                  if (needsWorkshopPicker && _serviceId != null)
                    _WorkshopPickerSection(
                      loading: _loadingWorkshops,
                      workshops: _recommendedWorkshops,
                      selectedId: _selectedWorkshopId,
                      serviceName: _serviceName ?? '',
                      onSelect: (id, _) =>
                          setState(() => _selectedWorkshopId = id),
                    ),

                  // Date picker
                  _PickerTile(
                    icon: Icons.calendar_today,
                    label: _selectedDate != null
                        ? '${_selectedDate!.year}-'
                              '${_selectedDate!.month.toString().padLeft(2, '0')}-'
                              '${_selectedDate!.day.toString().padLeft(2, '0')}'
                        : l10n.selectDate,
                    placeholder: _selectedDate == null,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(
                          const Duration(days: 1),
                        ),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: AppColors.glowBlue,
                              surface: AppColors.darkCard,
                              onSurface: Colors.white,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (date != null) setState(() => _selectedDate = date);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Time picker
                  _PickerTile(
                    icon: Icons.access_time,
                    label: _selectedTime != null
                        ? _selectedTime!.format(context)
                        : l10n.selectTime,
                    placeholder: _selectedTime == null,
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: AppColors.glowBlue,
                              surface: AppColors.darkCard,
                              onSurface: Colors.white,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (time != null) setState(() => _selectedTime = time);
                    },
                  ),
                  const SizedBox(height: 16),

                  AppTextField(
                    controller: _notesController,
                    label: l10n.notesOptional,
                    hint: l10n.anySpecialRequests,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 32),

                  BlocBuilder<CreateBookingCubit, CreateBookingState>(
                    builder: (context, state) {
                      return AppButton(
                        text: l10n.confirmBooking,
                        // Loading feedback is the full-screen wrench/gear
                        // overlay below, not a second spinner in the button.
                        isLoading: false,
                        onPressed: state is CreateBookingSubmitting
                            ? null
                            : () => _onSubmit(passedWorkshopId),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          BlocBuilder<CreateBookingCubit, CreateBookingState>(
            builder: (context, state) => state is CreateBookingSubmitting
                ? const _BookingProgressOverlay()
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  void _onSubmit(String? passedWorkshopId) {
    final l10n = S.of(context)!;
    final workshopId = passedWorkshopId ?? _selectedWorkshopId;
    if (_vehicleId == null ||
        _serviceId == null ||
        _selectedDate == null ||
        _selectedTime == null ||
        workshopId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.fillAllRequired),
          backgroundColor: const Color(0xFFF59E0B),
        ),
      );
      return;
    }
    final dateStr =
        '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';
    final timeStr =
        '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';

    context.read<CreateBookingCubit>().createBooking(
      CreateBookingRequestModel(
        vehicleId: _vehicleId!,
        workshopId: workshopId,
        serviceId: _serviceId!,
        bookingDate: dateStr,
        bookingTime: timeStr,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );
  }
}

// ── Booking-confirmation loading overlay ────────────────────────────────────

const _bookingProgressCaptions = [
  'Preparing your booking',
  'Contacting the workshop',
  'Scheduling your appointment',
  'Confirming your booking',
];

class _BookingProgressOverlay extends StatefulWidget {
  const _BookingProgressOverlay();

  @override
  State<_BookingProgressOverlay> createState() =>
      _BookingProgressOverlayState();
}

class _BookingProgressOverlayState extends State<_BookingProgressOverlay> {
  int _captionIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      setState(() {
        _captionIndex = (_captionIndex + 1) % _bookingProgressCaptions.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0xCC0A0F1A),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const WrenchGearLoadingIndicator(size: 64),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  _bookingProgressCaptions[_captionIndex],
                  key: ValueKey(_captionIndex),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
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
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 15),
      dropdownMenuEntries: items,
      onSelected: onSelected,
    );
  }
}

class _WorkshopPickerSection extends StatelessWidget {
  final bool loading;
  final List<WorkshopModel> workshops;
  final String? selectedId;
  final String serviceName;
  final void Function(String id, String? name) onSelect;

  const _WorkshopPickerSection({
    required this.loading,
    required this.workshops,
    required this.selectedId,
    required this.serviceName,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'Recommended for "$serviceName"',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF9CA3AF),
              letterSpacing: 0.3,
            ),
          ),
        ),
        if (loading) ...[
          const SkeletonCard(height: 76),
          const SizedBox(height: 10),
          const SkeletonCard(height: 76),
          const SizedBox(height: 10),
        ] else if (workshops.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.darkBorder),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Color(0xFF6B7280), size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No workshops found for this service. You can still proceed by selecting a workshop from the Workshops tab.',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                  ),
                ),
              ],
            ),
          )
        else
          ...workshops.map(
            (w) => _WorkshopOptionCard(
              workshop: w,
              isSelected: w.id == selectedId,
              onTap: () => onSelect(w.id, null),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _WorkshopOptionCard extends StatelessWidget {
  final WorkshopModel workshop;
  final bool isSelected;
  final VoidCallback onTap;

  const _WorkshopOptionCard({
    required this.workshop,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.glowBlue : AppColors.darkBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.glowBlue.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.store_rounded,
                color: AppColors.glowBlue,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workshop.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      RatingStars(rating: workshop.ratingAverage, size: 12),
                      const SizedBox(width: 6),
                      Text(
                        '${workshop.reviewCount} reviews',
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: workshop.isOpen
                              ? AppColors.success
                              : AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        workshop.isOpen ? 'Open' : 'Closed',
                        style: TextStyle(
                          color: workshop.isOpen
                              ? AppColors.success
                              : AppColors.error,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.glowBlue,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool placeholder;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.placeholder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.glowBlue, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: placeholder ? const Color(0xFF6B7280) : Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

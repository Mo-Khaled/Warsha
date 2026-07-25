import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/localization/arabic_digits.dart';
import 'package:warsha_app/core/localization/display_name.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_dropdown_menu.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/wrench_gear_loading_indicator.dart';
import 'package:warsha_app/core/widgets/section_header.dart';
import 'package:warsha_app/core/widgets/success_overlay.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/widgets/workshop_avatar.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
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
  final _mileageController = TextEditingController();
  String? _vehicleId;
  String? _serviceId;
  String? _serviceName;
  String? _categoryId;
  bool _serviceRequiresMileage = false;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  List<VehicleModel> _vehicles = [];
  bool _vehiclesLoaded = false;

  String? _selectedWorkshopId;
  List<WorkshopModel> _recommendedWorkshops = [];
  bool _loadingWorkshops = false;
  bool _formSubmitted = false;

  WorkshopModel? _passedWorkshop;
  bool _loadingPassedWorkshop = false;

  @override
  void initState() {
    super.initState();
    context.read<LookupCubit>().loadAll();
    _loadVehicles();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPassedWorkshop());
  }

  Future<void> _loadPassedWorkshop() async {
    final passedWorkshopId = GoRouterState.of(context).extra as String?;
    if (passedWorkshopId == null) return;
    setState(() => _loadingPassedWorkshop = true);
    final result = await sl<WorkshopRepository>().getWorkshop(passedWorkshopId);
    if (!mounted) return;
    setState(() {
      _passedWorkshop = result.fold((_) => null, (w) => w);
      _loadingPassedWorkshop = false;
    });
  }

  Future<void> _loadVehicles() async {
    final result = await sl<VehicleRepository>().getVehicles();
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() => _vehiclesLoaded = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${S.of(context)!.failedToLoadVehicles}: ${failure.message}',
            ),
            backgroundColor: context.appColors.error,
          ),
        );
      },
      (vehicles) => setState(() {
        _vehicles = vehicles;
        _vehiclesLoaded = true;
      }),
    );
  }

  Future<void> _loadRecommendedWorkshops(String categoryName) async {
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
              s.toLowerCase().contains(categoryName.toLowerCase()) ||
              categoryName.toLowerCase().contains(s.toLowerCase()),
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
    _mileageController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = now;
    final lastDate = now.add(const Duration(days: 90));
    var initial = _selectedDate ?? now.add(const Duration(days: 1));
    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;

    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: context.appColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        var selected = initial;
        return SafeArea(
          child: SizedBox(
            height: 300,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, selected),
                        child: Text(S.of(context)!.done),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      brightness: Theme.of(context).brightness,
                      textTheme: CupertinoTextThemeData(
                        dateTimePickerTextStyle: TextStyle(
                          color: context.appColors.textPrimary,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: initial,
                      minimumDate: firstDate,
                      maximumDate: lastDate,
                      onDateTimeChanged: (d) => selected = d,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final initialTime = _selectedTime ?? TimeOfDay.now();
    final initial = DateTime(2000, 1, 1, initialTime.hour, initialTime.minute);

    final picked = await showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: context.appColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        var selected = initial;
        return SafeArea(
          child: SizedBox(
            height: 300,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(
                          context,
                          TimeOfDay(
                            hour: selected.hour,
                            minute: selected.minute,
                          ),
                        ),
                        child: Text(S.of(context)!.done),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      brightness: Theme.of(context).brightness,
                      textTheme: CupertinoTextThemeData(
                        dateTimePickerTextStyle: TextStyle(
                          color: context.appColors.textPrimary,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.time,
                      initialDateTime: initial,
                      use24hFormat: false,
                      onDateTimeChanged: (d) => selected = d,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    if (_vehiclesLoaded && _vehicles.isEmpty) {
      return DarkScaffold(
        title: l10n.bookAService,
        body: EmptyState(
          icon: Icons.directions_car_outlined,
          message: l10n.addVehicleFirstToBook,
          actionLabel: l10n.addVehicle,
          onAction: () => context.push('/customer/vehicles/add'),
        ),
      );
    }

    final passedWorkshopId = GoRouterState.of(context).extra as String?;
    final lookupState = context.watch<LookupCubit>().state;
    final needsWorkshopPicker = passedWorkshopId == null;

    return BlocListener<CreateBookingCubit, CreateBookingState>(
      listener: (context, state) {
        if (state is CreateBookingSuccess) {
          SuccessOverlay.show(context, l10n.bookingCreated);
          context.pop();
        } else if (state is CreateBookingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: context.appColors.error,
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
                  // ── Vehicle & service ────────────────────────────────
                  SectionHeader(label: l10n.sectionVehicleService),
                  const SizedBox(height: 10),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DarkDropdownMenu<String>(
                          label: l10n.selectVehicle,
                          items: _vehicles
                              .map(
                                (v) => DropdownMenuEntry(
                                  value: v.id,
                                  label:
                                      '${vehicleDisplayName(context, v)} '
                                      '(${localizeYear(context, v.year)})',
                                ),
                              )
                              .toList(),
                          onSelected: (id) {
                            setState(() {
                              _vehicleId = id;
                              final vehicle = _vehicles
                                  .cast<VehicleModel?>()
                                  .firstWhere(
                                    (v) => v?.id == id,
                                    orElse: () => null,
                                  );
                              if (vehicle != null) {
                                _mileageController.text = vehicle.mileage
                                    .toString();
                              }
                            });
                          },
                        ),
                        if (_formSubmitted && _vehicleId == null)
                          _FieldError(l10n.pleaseSelectVehicle),
                        const SizedBox(height: 16),

                        DarkDropdownMenu<String>(
                          label: l10n.selectServiceCategory,
                          items: lookupState.serviceCategories
                              .map(
                                (c) => DropdownMenuEntry(
                                  value: c.id,
                                  label: localizeServiceCategory(
                                    context,
                                    c.name,
                                  ),
                                ),
                              )
                              .toList(),
                          onSelected: (categoryId) {
                            if (categoryId == null) return;
                            final servicesInCategory = lookupState.services
                                .where((s) => s.categoryId == categoryId)
                                .toList();
                            final category = lookupState.serviceCategories
                                .firstWhere((c) => c.id == categoryId);
                            setState(() {
                              _categoryId = categoryId;
                              if (servicesInCategory.length == 1) {
                                final only = servicesInCategory.single;
                                _serviceId = only.id;
                                _serviceName = only.name;
                                _serviceRequiresMileage = only.requiresMileage;
                              } else {
                                // Multiple services in this category — the
                                // user must pick the specific one below
                                // rather than the app guessing for them.
                                _serviceId = null;
                                _serviceName = null;
                                _serviceRequiresMileage = false;
                              }
                            });
                            if (needsWorkshopPicker) {
                              _loadRecommendedWorkshops(category.name);
                            }
                          },
                        ),
                        if (_formSubmitted && _categoryId == null)
                          _FieldError(l10n.pleaseSelectServiceCategory),

                        if (_categoryId != null)
                          _ServiceDropdown(
                            categoryId: _categoryId!,
                            services: lookupState.services
                                .where((s) => s.categoryId == _categoryId)
                                .toList(),
                            selectedServiceId: _serviceId,
                            showError: _formSubmitted && _serviceId == null,
                            onSelected: (service) {
                              setState(() {
                                _serviceId = service.id;
                                _serviceName = service.name;
                                _serviceRequiresMileage =
                                    service.requiresMileage;
                              });
                            },
                          ),

                        if (_serviceRequiresMileage) ...[
                          const SizedBox(height: 16),
                          AppTextField(
                            controller: _mileageController,
                            label: l10n.currentMileageLabel,
                            hint: l10n.currentMileageHint,
                            keyboardType: TextInputType.number,
                          ),
                          if (_formSubmitted &&
                              int.tryParse(_mileageController.text.trim()) ==
                                  null)
                            _FieldError(l10n.pleaseEnterCurrentMileage),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Selected-workshop banner (shown when arriving from a
                  // workshop's own page, so the customer can see and confirm
                  // which workshop they're booking with).
                  if (!needsWorkshopPicker) ...[
                    SectionHeader(label: l10n.sectionWorkshop),
                    const SizedBox(height: 10),
                    _SelectedWorkshopBanner(
                      loading: _loadingPassedWorkshop,
                      workshop: _passedWorkshop,
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Workshop picker (shown only when arriving without a preset workshopId)
                  if (needsWorkshopPicker && _categoryId != null) ...[
                    SectionHeader(label: l10n.sectionWorkshop),
                    const SizedBox(height: 10),
                    _WorkshopPickerSection(
                      loading: _loadingWorkshops,
                      workshops: _recommendedWorkshops,
                      selectedId: _selectedWorkshopId,
                      serviceName: _serviceName ?? '',
                      onSelect: (id, _) =>
                          setState(() => _selectedWorkshopId = id),
                    ),
                    if (_formSubmitted &&
                        passedWorkshopId == null &&
                        _selectedWorkshopId == null)
                      _FieldError(l10n.pleaseChooseWorkshop),
                    const SizedBox(height: 24),
                  ],

                  // ── Schedule ─────────────────────────────────────────
                  SectionHeader(label: l10n.sectionSchedule),
                  const SizedBox(height: 10),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PickerTile(
                          icon: Icons.calendar_today,
                          label: _selectedDate != null
                              ? '${_selectedDate!.year}-'
                                    '${_selectedDate!.month.toString().padLeft(2, '0')}-'
                                    '${_selectedDate!.day.toString().padLeft(2, '0')}'
                              : l10n.selectDate,
                          placeholder: _selectedDate == null,
                          hasError: _formSubmitted && _selectedDate == null,
                          onTap: _pickDate,
                        ),
                        const SizedBox(height: 12),
                        _PickerTile(
                          icon: Icons.access_time,
                          label: _selectedTime != null
                              ? _selectedTime!.format(context)
                              : l10n.selectTime,
                          placeholder: _selectedTime == null,
                          hasError: _formSubmitted && _selectedTime == null,
                          onTap: _pickTime,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Notes ────────────────────────────────────────────
                  SectionHeader(label: l10n.sectionNotes),
                  const SizedBox(height: 10),
                  GlassCard(
                    child: AppTextField(
                      controller: _notesController,
                      label: l10n.notesOptional,
                      hint: l10n.anySpecialRequests,
                      maxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 32),

                  BlocSelector<CreateBookingCubit, CreateBookingState, bool>(
                    selector: (state) => state is CreateBookingSubmitting,
                    builder: (context, isSubmitting) => AppButton(
                      text: l10n.confirmBooking,
                      isLoading: false,
                      onPressed: isSubmitting
                          ? null
                          : () => _onSubmit(passedWorkshopId),
                    ),
                  ),
                ],
              ),
            ),
          ),
          BlocSelector<CreateBookingCubit, CreateBookingState, bool>(
            selector: (state) => state is CreateBookingSubmitting,
            builder: (context, isSubmitting) => isSubmitting
                ? const _BookingProgressOverlay()
                : SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Future<void> _onSubmit(String? passedWorkshopId) async {
    final l10n = S.of(context)!;
    setState(() => _formSubmitted = true);
    final workshopId = passedWorkshopId ?? _selectedWorkshopId;
    if (_vehicleId == null ||
        _serviceId == null ||
        _selectedDate == null ||
        _selectedTime == null ||
        workshopId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.fillAllRequired),
          backgroundColor: context.appColors.amber,
        ),
      );
      return;
    }

    final mileage = int.tryParse(_mileageController.text.trim());
    if (_serviceRequiresMileage && mileage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pleaseEnterCurrentMileage),
          backgroundColor: context.appColors.amber,
        ),
      );
      return;
    }

    if (_serviceRequiresMileage && mileage != null) {
      final mileageResult = await sl<VehicleRepository>().updateMileage(
        _vehicleId!,
        mileage,
      );
      if (!mounted) return;
      final failed = mileageResult.fold((_) => true, (_) => false);
      if (failed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.failedToUpdateMileage),
            backgroundColor: context.appColors.error,
          ),
        );
        return;
      }
    }

    final dateStr =
        '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';
    final timeStr =
        '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';

    if (!mounted) return;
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

List<String> _bookingProgressCaptions(S l10n) => [
  l10n.preparingYourBooking,
  l10n.contactingTheWorkshop,
  l10n.schedulingYourAppointment,
  l10n.confirmingYourBooking,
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
    _timer = Timer.periodic(Duration(milliseconds: 900), (_) {
      setState(() {
        _captionIndex =
            (_captionIndex + 1) %
            _bookingProgressCaptions(S.of(context)!).length;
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
    final l10n = S.of(context)!;
    return Positioned.fill(
      child: ColoredBox(
        color: Color(0xCC0A0F1A),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              WrenchGearLoadingIndicator(size: 64),
              SizedBox(height: 24),
              AnimatedSwitcher(
                duration: Duration(milliseconds: 250),
                child: Text(
                  _bookingProgressCaptions(l10n)[_captionIndex],
                  key: ValueKey(_captionIndex),
                  style: TextStyle(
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

class _SelectedWorkshopBanner extends StatelessWidget {
  final bool loading;
  final WorkshopModel? workshop;

  const _SelectedWorkshopBanner({
    required this.loading,
    required this.workshop,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) return SkeletonCard(height: 76);
    final workshop = this.workshop;
    if (workshop == null) {
      return Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.appColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.appColors.border),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: context.appColors.textTertiary,
              size: 18,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Couldn\'t load this workshop\'s details.',
                style: TextStyle(
                  color: context.appColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.appColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.glowBlue, width: 2),
      ),
      child: Row(
        children: [
          WorkshopAvatar(
            name: workshop.name,
            photos: workshop.photos,
            size: 44,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workshop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    RatingStars(rating: workshop.ratingAverage, size: 12),
                    SizedBox(width: 6),
                    Text(
                      '${workshop.reviewCount} reviews',
                      style: TextStyle(
                        color: context.appColors.textMuted,
                        fontSize: 11,
                      ),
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
          padding: EdgeInsets.only(bottom: 10),
          child: Text(
            S
                .of(context)!
                .recommendedForService(
                  localizeServiceName(context, serviceName),
                ),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.appColors.textMuted,
              letterSpacing: 0.3,
            ),
          ),
        ),
        if (loading) ...[
          SkeletonCard(height: 76),
          SizedBox(height: 10),
          SkeletonCard(height: 76),
          SizedBox(height: 10),
        ] else if (workshops.isEmpty)
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.appColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.appColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: context.appColors.textTertiary,
                  size: 18,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No workshops found for this service. You can still proceed by selecting a workshop from the Workshops tab.',
                    style: TextStyle(
                      color: context.appColors.textMuted,
                      fontSize: 12,
                    ),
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
        SizedBox(height: 16),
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
    final l10n = S.of(context)!;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 180),
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.appColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? context.appColors.glowBlue
                : context.appColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            WorkshopAvatar(
              name: workshop.name,
              photos: workshop.photos,
              size: 40,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workshop.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.appColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      RatingStars(rating: workshop.ratingAverage, size: 12),
                      SizedBox(width: 6),
                      Text(
                        '${workshop.reviewCount} reviews',
                        style: TextStyle(
                          color: context.appColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      SizedBox(width: 8),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: workshop.isOpen
                              ? context.appColors.success
                              : context.appColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        workshop.isOpen ? l10n.open : l10n.closed,
                        style: TextStyle(
                          color: workshop.isOpen
                              ? context.appColors.success
                              : context.appColors.error,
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
              Icon(
                Icons.check_circle_rounded,
                color: context.appColors.glowBlue,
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
  final bool hasError;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.placeholder,
    required this.onTap,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: context.appColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasError
                ? context.appColors.error
                : context.appColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: hasError
                  ? context.appColors.error
                  : context.appColors.glowBlue,
              size: 20,
            ),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: placeholder
                    ? context.appColors.textTertiary
                    : context.appColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The specific-service picker shown once a category is chosen — resets
/// itself (via the [ValueKey] on the underlying dropdown) whenever
/// [categoryId] changes, since Flutter's `DropdownMenu` only honors
/// `initialSelection` on first build otherwise.
class _ServiceDropdown extends StatelessWidget {
  final String categoryId;
  final List<ServiceModel> services;
  final String? selectedServiceId;
  final bool showError;
  final ValueChanged<ServiceModel> onSelected;

  const _ServiceDropdown({
    required this.categoryId,
    required this.services,
    required this.selectedServiceId,
    required this.showError,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (services.length <= 1) return const SizedBox.shrink();
    final l10n = S.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        DarkDropdownMenu<String>(
          key: ValueKey(categoryId),
          label: l10n.selectService,
          initialValue: selectedServiceId,
          items: services
              .map(
                (s) => DropdownMenuEntry(
                  value: s.id,
                  label: localizeServiceName(context, s.name),
                ),
              )
              .toList(),
          onSelected: (serviceId) {
            if (serviceId == null) return;
            onSelected(services.firstWhere((s) => s.id == serviceId));
          },
        ),
        if (showError) _FieldError(l10n.pleaseSelectService),
      ],
    );
  }
}

class _FieldError extends StatelessWidget {
  final String message;

  const _FieldError(this.message);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        message,
        style: TextStyle(color: context.appColors.error, fontSize: 12),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/features/booking/data/models/create_booking_request_model.dart';
import 'package:warsha_app/features/booking/presentation/bloc/create_booking_cubit.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/data/repositories/vehicle_repository.dart';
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
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  List<VehicleModel> _vehicles = [];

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
        SnackBar(content: Text('${S.of(context)!.failedToLoadVehicles}: ${failure.message}'), backgroundColor: Colors.red),
      ),
      (vehicles) => setState(() => _vehicles = vehicles),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final workshopId = GoRouterState.of(context).extra as String?;
    final lookupState = context.watch<LookupCubit>().state;

    return BlocListener<CreateBookingCubit, CreateBookingState>(
      listener: (context, state) {
        if (state is CreateBookingSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Booking created!'), backgroundColor: Colors.green),
          );
          context.pop();
        } else if (state is CreateBookingError) {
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
          title: Text(l10n.bookAService, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: l10n.selectVehicle),
                items: _vehicles
                    .map((v) => DropdownMenuItem(
                          value: v.id,
                          child: Text('${v.brandName ?? ''} ${v.modelName ?? ''} (${v.year})'),
                        ))
                    .toList(),
                onChanged: (id) => setState(() => _vehicleId = id),
                validator: (v) => v == null ? l10n.required : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: l10n.selectService),
                items: lookupState.services
                    .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                    .toList(),
                onChanged: (id) => setState(() => _serviceId = id),
                validator: (v) => v == null ? l10n.required : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                leading: const Icon(Icons.calendar_today, color: Color(0xFF2563EB)),
                title: Text(
                  _selectedDate != null
                      ? '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}'
                      : l10n.selectDate,
                  style: TextStyle(color: _selectedDate != null ? null : const Color(0xFF9CA3AF)),
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                  );
                  if (date != null) setState(() => _selectedDate = date);
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                leading: const Icon(Icons.access_time, color: Color(0xFF2563EB)),
                title: Text(
                  _selectedTime != null ? _selectedTime!.format(context) : l10n.selectTime,
                  style: TextStyle(color: _selectedTime != null ? null : const Color(0xFF9CA3AF)),
                ),
                onTap: () async {
                  final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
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
                    onPressed: state is CreateBookingSubmitting ? null : () => _onSubmit(workshopId),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSubmit(String? workshopId) {
    if (_vehicleId == null || _serviceId == null || _selectedDate == null || workshopId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context)!.fillAllRequired), backgroundColor: Colors.orange),
      );
      return;
    }
    final dateStr =
        '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';
    if (_selectedTime == null) return;
    final timeStr =
        '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';

    context.read<CreateBookingCubit>().createBooking(
          CreateBookingRequestModel(
            vehicleId: _vehicleId!,
            workshopId: workshopId,
            serviceId: _serviceId!,
            bookingDate: dateStr,
            bookingTime: timeStr,
            notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          ),
        );
  }
}

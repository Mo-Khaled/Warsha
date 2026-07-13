import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/features/workshop/data/models/working_hours_model.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class WorkingHoursScreen extends StatefulWidget {
  const WorkingHoursScreen({super.key});

  @override
  State<WorkingHoursScreen> createState() => _WorkingHoursScreenState();
}

class _WorkingHoursScreenState extends State<WorkingHoursScreen> {
  List<String> _dayNames(S l10n) => [
        l10n.monday,
        l10n.tuesday,
        l10n.wednesday,
        l10n.thursday,
        l10n.friday,
        l10n.saturday,
        l10n.sunday,
      ];

  late List<_DaySchedule> _days;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _days = List.generate(7, (i) => _DaySchedule(dayOfWeek: i));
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
                content: Text(S.of(context)!.workingHoursSaved),
                backgroundColor: context.appColors.success,
              ),
            );
            context.pop();
          } else if (state is MyWorkshopError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: context.appColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is MyWorkshopLoading && !_initialized) {
            return const DarkScaffold(
              title: '',
              body: LoadingIndicator(),
            );
          }
          if (state is MyWorkshopLoaded && !_initialized) {
            for (final h in state.workingHours) {
              if (h.dayOfWeek < 7) {
                _days[h.dayOfWeek] = _DaySchedule(
                  dayOfWeek: h.dayOfWeek,
                  isClosed: h.isClosed,
                  openTime: h.openTime ?? '09:00',
                  closeTime: h.closeTime ?? '18:00',
                );
              }
            }
            _initialized = true;
          }

          final workshopId =
              state is MyWorkshopLoaded ? state.workshop.id : null;
          final l10n = S.of(context)!;
          final dayNamesList = _dayNames(l10n);

          return DarkScaffold(
            title: l10n.workingHours,
            body: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _copyToAllDays(dayNamesList),
                      icon: Icon(
                        Icons.copy_all_rounded,
                        size: 16,
                        color: context.appColors.glowBlue,
                      ),
                      label: Text(
                        'Copy ${dayNamesList[0]} to all days',
                        style: TextStyle(
                          color: context.appColors.glowBlue,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    itemCount: 7,
                    itemBuilder: (context, index) => EntranceFadeSlide(
                      delay: Duration(milliseconds: 60 * index),
                      child: _DayTile(
                        dayName: dayNamesList[index],
                        schedule: _days[index],
                        onChanged: (schedule) =>
                            setState(() => _days[index] = schedule),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: AppButton(
                    text: l10n.saveHours,
                    onPressed: workshopId == null || state is MyWorkshopLoading
                        ? null
                        : () => _onSave(context, workshopId),
                    isLoading: state is MyWorkshopLoading,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _copyToAllDays(List<String> dayNamesList) {
    final reference = _days[0];
    setState(() {
      for (var i = 1; i < _days.length; i++) {
        if (_days[i].isClosed) continue;
        _days[i] = _DaySchedule(
          dayOfWeek: _days[i].dayOfWeek,
          isClosed: false,
          openTime: reference.openTime,
          closeTime: reference.closeTime,
        );
      }
    });
  }

  void _onSave(BuildContext context, String workshopId) {
    final hours = _days
        .map(
          (d) => WorkingHoursModel(
            dayOfWeek: d.dayOfWeek,
            isClosed: d.isClosed,
            openTime: d.isClosed ? null : d.openTime,
            closeTime: d.isClosed ? null : d.closeTime,
          ),
        )
        .toList();
    _initialized = true;
    context.read<MyWorkshopCubit>().saveWorkingHours(workshopId, hours);
  }
}

class _DaySchedule {
  final int dayOfWeek;
  bool isClosed;
  String openTime;
  String closeTime;

  _DaySchedule({
    required this.dayOfWeek,
    this.isClosed = false,
    this.openTime = '09:00',
    this.closeTime = '18:00',
  });
}

class _DayTile extends StatelessWidget {
  final String dayName;
  final _DaySchedule schedule;
  final ValueChanged<_DaySchedule> onChanged;

  const _DayTile({
    required this.dayName,
    required this.schedule,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: GlassCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    dayName,
                    style: TextStyle(
                      color: context.appColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  schedule.isClosed ? l10n.closed : l10n.openTime,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: schedule.isClosed
                        ? context.appColors.error
                        : context.appColors.success,
                  ),
                ),
                SizedBox(width: 8),
                Switch(
                  value: !schedule.isClosed,
                  activeTrackColor: context.appColors.glowBlue.withValues(alpha: 0.5),
                  activeThumbColor: context.appColors.glowBlue,
                  inactiveTrackColor: context.appColors.border,
                  onChanged: (open) {
                    schedule.isClosed = !open;
                    onChanged(schedule);
                  },
                ),
              ],
            ),
            if (!schedule.isClosed) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: _TimePicker(
                      label: l10n.openTime,
                      value: schedule.openTime,
                      onChanged: (time) {
                        schedule.openTime = time;
                        onChanged(schedule);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimePicker(
                      label: l10n.closeTime,
                      value: schedule.closeTime,
                      onChanged: (time) {
                        schedule.closeTime = time;
                        onChanged(schedule);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _format12h(String value) {
  final parts = value.split(':');
  final hour = int.parse(parts[0]);
  final minute = int.parse(parts[1]);
  final suffix = hour >= 12 ? 'PM' : 'AM';
  final hour12 = hour % 12 == 0 ? 12 : hour % 12;
  return '$hour12:${minute.toString().padLeft(2, '0')} $suffix';
}

class _TimePicker extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  const _TimePicker({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  TimeOfDay get _currentTime {
    final parts = value.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Future<void> _pickTime(BuildContext context) async {
    if (!kIsWeb && Platform.isIOS) {
      await _pickCupertinoTime(context);
    } else {
      await _pickMaterialTime(context);
    }
  }

  Future<void> _pickMaterialTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _currentTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: (Theme.of(context).brightness == Brightness.dark
                  ? ColorScheme.dark
                  : ColorScheme.light)(
            primary: context.appColors.glowBlue,
            surface: context.appColors.card,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) _emit(picked.hour, picked.minute);
  }

  Future<void> _pickCupertinoTime(BuildContext context) async {
    final initial = _currentTime;
    var selected = DateTime(2024, 1, 1, initial.hour, initial.minute);

    await showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        height: 260,
        color: context.appColors.card,
        child: Column(
          children: [
            SizedBox(
              height: 216,
              child: CupertinoTheme(
                data: const CupertinoThemeData(brightness: Brightness.dark),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: selected,
                  use24hFormat: false,
                  onDateTimeChanged: (dt) => selected = dt,
                ),
              ),
            ),
            CupertinoButton(
              child: Text('Done'),
              onPressed: () {
                _emit(selected.hour, selected.minute);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _emit(int hour, int minute) {
    onChanged(
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scaleTo: 0.97,
      onTap: () => _pickTime(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: context.appColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.appColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: context.appColors.textTertiary,
                ),
                SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: context.appColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(
              _format12h(value),
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

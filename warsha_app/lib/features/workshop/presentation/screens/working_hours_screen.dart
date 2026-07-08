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
    _days = List.generate(
      7,
      (i) => _DaySchedule(dayOfWeek: i, isClosed: i == 4),
    );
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
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    dayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Switch(
                  value: !schedule.isClosed,
                  activeTrackColor: AppColors.glowBlue.withValues(alpha: 0.5),
                  activeThumbColor: AppColors.glowBlue,
                  inactiveTrackColor: AppColors.darkBorder,
                  onChanged: (open) {
                    schedule.isClosed = !open;
                    onChanged(schedule);
                  },
                ),
              ],
            ),
            if (!schedule.isClosed)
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
            if (schedule.isClosed)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.closed,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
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

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scaleTo: 0.97,
      onTap: () async {
        final parts = value.split(':');
        final initial = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
        final picked = await showTimePicker(
          context: context,
          initialTime: initial,
          builder: (context, child) => Theme(
            data: ThemeData.dark().copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppColors.glowBlue,
                surface: AppColors.darkCard,
              ),
            ),
            child: child!,
          ),
        );
        if (picked != null) {
          onChanged(
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.darkBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.access_time_rounded,
              size: 14,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 6),
            Text(
              '$label: $value',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/**
 * Working hours: the workshop name, one grouped card with a row per day (day
 * and open switch, then the opening and closing time pills; "closed" when off), a note
 * that closed days can't be booked, save in the bottom bar. Logic is the port
 * of working_hours_screen.dart: "copy the first day to all days", save. Adds a check Flutter lacked: closing
 * time must come after opening time.
 */
import { useState } from 'react';
import { Switch, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { putWorkshopIdWorkingHours } from '@warsha/api';
import { AppButton, BottomActionBar, Card, DateTimeField, Divider, ErrorView, FieldError, Icon, LoadingView, PressScale, Screen, Text, toast } from '@/components/ui';
import { Info } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { formatTime } from '@/features/customer/screens/shared';
import { useMyWorkshop, useWorkingHours } from '../api';
import { copyFirstDayToOpenDays, DAY_KEYS, dateToTime, invalidDays, timeToDate, toWorkingHoursRequest, weekFromServer, type DaySchedule } from '../logic';

export function WorkingHoursScreen() {
  const { t } = useTranslation();
  const workshop = useMyWorkshop();
  const id = workshop.data?.id;
  const hours = useWorkingHours(id);

  if (workshop.isPending || (id && hours.isPending)) return <Screen title={t('workingHours')}><LoadingView /></Screen>;
  const error = workshop.error ?? hours.error;
  if (error || !id) {
    return (
      <Screen title={t('workingHours')}>
        <ErrorView error={error} message={error ? undefined : t('noWorkshopYet')} onRetry={() => void Promise.all([workshop.refetch(), hours.refetch()])} />
      </Screen>
    );
  }
  // Keyed so the form starts from the loaded hours.
  return <HoursForm key={id} workshopId={id} workshopName={workshop.data?.name} initial={weekFromServer(hours.data)} />;
}

function HoursForm({ workshopId, workshopName, initial }: { workshopId: string; workshopName?: string | null; initial: DaySchedule[] }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [week, setWeek] = useState(initial);
  const [error, setError] = useState<string>();
  const dayName = (i: number) => t(DAY_KEYS[i]!);

  const update = (i: number, patch: Partial<DaySchedule>) => {
    setError(undefined);
    setWeek((w) => w.map((d, j) => (j === i ? { ...d, ...patch } : d)));
  };

  const save = useMutation({
    mutationFn: () => putWorkshopIdWorkingHours(workshopId, toWorkingHoursRequest(week)),
    onSuccess: () => {
      void refresh('workshop');
      toast.success(t('workingHoursSaved'));
      router.back();
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const submit = () => {
    const bad = invalidDays(week);
    if (bad.length) return setError(t('closeAfterOpen', { days: bad.map(dayName).join('، ') }));
    save.mutate();
  };

  return (
    <Screen
      title={t('workingHours')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={t('save')} loading={save.isPending} onPress={submit} />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 8 }}>
        <View className="flex-row items-center" style={{ gap: 12, paddingHorizontal: 4 }}>
          <Text style={{ flex: 1, color: colors.textSecondary, fontSize: 15 }} numberOfLines={1}>
            {workshopName ?? ''}
          </Text>
          <PressScale haptic={false} onPress={() => setWeek(copyFirstDayToOpenDays)} accessibilityRole="button" style={{ paddingVertical: 6 }}>
            <Text weight={600} style={{ fontSize: 14, color: colors.accent }}>
              {t('copyDayToAll', { day: dayName(0) })}
            </Text>
          </PressScale>
        </View>

        <Card padding={0} style={{ paddingHorizontal: 16 }}>
          {week.map((d, i) => (
            <View key={d.dayOfWeek}>
              {i > 0 ? <Divider /> : null}
              <View style={{ paddingVertical: 12, gap: 10 }}>
                <View className="flex-row items-center" style={{ gap: 8 }}>
                  <Text weight={700} style={{ flex: 1, fontSize: 16 }} numberOfLines={1}>
                    {dayName(i)}
                  </Text>
                  {d.isClosed ? <Text style={{ color: colors.textTertiary, fontSize: 15 }}>{t('closed')}</Text> : null}
                  <Switch
                    value={!d.isClosed}
                    onValueChange={(open) => update(i, { isClosed: !open })}
                    trackColor={{ true: colors.accent, false: colors.cardHighlightStrong }}
                    accessibilityLabel={dayName(i)}
                  />
                </View>
                {!d.isClosed ? (
                  <View className="flex-row items-center" style={{ gap: 8 }}>
                    <DateTimeField
                      compact
                      mode="time"
                      label={`${dayName(i)} · ${t('openTime')}`}
                      value={timeToDate(d.openTime)}
                      display={(v) => formatTime(dateToTime(v))}
                      onChange={(v) => update(i, { openTime: dateToTime(v) })}
                    />
                    <Text style={{ color: colors.textSecondary, fontSize: 14 }}>{t('timeTo')}</Text>
                    <DateTimeField
                      compact
                      mode="time"
                      label={`${dayName(i)} · ${t('closeTime')}`}
                      value={timeToDate(d.closeTime)}
                      display={(v) => formatTime(dateToTime(v))}
                      onChange={(v) => update(i, { closeTime: dateToTime(v) })}
                    />
                  </View>
                ) : null}
              </View>
            </View>
          ))}
        </Card>

        <View className="flex-row items-center" style={{ gap: 6, paddingHorizontal: 4, marginTop: 4 }}>
          <Icon icon={Info} size={16} color={colors.textSecondary} />
          <Text style={{ flex: 1, color: colors.textSecondary, fontSize: 13 }}>{t('closedDaysNote')}</Text>
        </View>
        <FieldError message={error} />
      </View>
    </Screen>
  );
}

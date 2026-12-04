/**
 * Port of working_hours_screen.dart: open/closed and hours per day,
 * "copy Monday to all days", save. Adds a check Flutter lacked: closing
 * time must come after opening time.
 */
import { useState } from 'react';
import { ScrollView, Switch, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { putWorkshopIdWorkingHours } from '@warsha/api';
import { AppButton, Card, DateTimeField, ErrorView, FieldError, LoadingView, PressScale, Screen, Text, toast } from '@/components/ui';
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
  return <HoursForm key={id} workshopId={id} initial={weekFromServer(hours.data)} />;
}

function HoursForm({ workshopId, initial }: { workshopId: string; initial: DaySchedule[] }) {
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
    <Screen title={t('workingHours')}>
      <ScrollView contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 24 }}>
        <PressScale onPress={() => setWeek(copyFirstDayToOpenDays)} accessibilityRole="button" style={{ alignSelf: 'flex-end', padding: 8 }}>
          <Text weight={700} style={{ color: colors.primary }}>
            {t('copyDayToAll', { day: dayName(0) })}
          </Text>
        </PressScale>
        {week.map((d, i) => (
          <Card key={d.dayOfWeek}>
            <View className="flex-row items-center" style={{ gap: 8 }}>
              <Text weight={700} style={{ flex: 1 }}>
                {dayName(i)}
              </Text>
              <Text style={{ color: d.isClosed ? colors.error : colors.success, fontSize: 12 }}>{d.isClosed ? t('closed') : t('open')}</Text>
              <Switch value={!d.isClosed} onValueChange={(open) => update(i, { isClosed: !open })} accessibilityLabel={dayName(i)} />
            </View>
            {!d.isClosed ? (
              <View className="flex-row" style={{ gap: 12, marginTop: 12 }}>
                <View style={{ flex: 1 }}>
                  <DateTimeField mode="time" label={t('openTime')} value={timeToDate(d.openTime)} display={(v) => formatTime(dateToTime(v))} onChange={(v) => update(i, { openTime: dateToTime(v) })} />
                </View>
                <View style={{ flex: 1 }}>
                  <DateTimeField mode="time" label={t('closeTime')} value={timeToDate(d.closeTime)} display={(v) => formatTime(dateToTime(v))} onChange={(v) => update(i, { closeTime: dateToTime(v) })} />
                </View>
              </View>
            ) : null}
          </Card>
        ))}
        <FieldError message={error} />
        <AppButton text={t('saveHours')} loading={save.isPending} onPress={submit} />
      </ScrollView>
    </Screen>
  );
}

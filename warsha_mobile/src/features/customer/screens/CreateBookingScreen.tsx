/**
 * Port of create_booking_screen.dart: vehicle, service (category, then the
 * specific service), workshop (preset or recommended), date, time, notes.
 * Services that need mileage update the vehicle's mileage first.
 */
import { useMemo, useState } from 'react';
import { ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { patchVehicleIdMileage, postBooking, useGetVehicle, useGetWorkshopId, useGetWorkshopSearch } from '@warsha/api';
import {
  AppButton,
  AppTextField,
  Card,
  DateTimeField,
  EmptyState,
  FieldError,
  LoadingView,
  PressScale,
  RatingStars,
  Screen,
  SectionHeader,
  SelectField,
  Text,
  toast,
} from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { localizeServiceCategory, localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { useServiceCatalog } from '../api';
import { bookingDateRange, toApiDate, toApiTime } from '../logic/bookings';
import { formatMileageInput, parseMileage, vehicleTitleWithYear } from '../logic/vehicles';
import { recommendWorkshops } from '../logic/workshops';
import { formatDate, formatTime } from './shared';

export function CreateBookingScreen() {
  const { workshopId: presetWorkshopId } = useLocalSearchParams<{ workshopId?: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const vehicles = useGetVehicle();
  const { categories, services } = useServiceCatalog();
  const presetWorkshop = useGetWorkshopId(presetWorkshopId ?? '', { query: { enabled: !!presetWorkshopId } });
  const allWorkshops = useGetWorkshopSearch(undefined, { query: { enabled: !presetWorkshopId } });

  const [vehicleId, setVehicleId] = useState<string | null>(null);
  const [categoryId, setCategoryId] = useState<string | null>(null);
  const [serviceId, setServiceId] = useState<string | null>(null);
  const [workshopId, setWorkshopId] = useState<string | null>(presetWorkshopId ?? null);
  const [date, setDate] = useState<Date | null>(null);
  const [time, setTime] = useState<Date | null>(null);
  const [mileage, setMileage] = useState('');
  const [notes, setNotes] = useState('');
  const [submitted, setSubmitted] = useState(false);

  const categoryServices = useMemo(() => services.filter((s) => s.categoryId === categoryId), [services, categoryId]);
  const service = services.find((s) => s.id === serviceId);
  const needsMileage = !!service?.requiresMileage;
  const category = categories.find((c) => c.id === categoryId);
  const recommended = useMemo(
    () => (category ? recommendWorkshops(allWorkshops.data ?? [], category.name ?? '') : []),
    [allWorkshops.data, category],
  );
  const range = useMemo(() => bookingDateRange(), []);

  const book = useMutation({
    mutationFn: async () => {
      const km = parseMileage(mileage);
      if (needsMileage && km != null) {
        try {
          await patchVehicleIdMileage(vehicleId!, km);
        } catch {
          throw new Error('MILEAGE_UPDATE_FAILED');
        }
      }
      return postBooking({
        vehicleId: vehicleId!,
        workshopId: workshopId!,
        serviceId: serviceId!,
        bookingDate: toApiDate(date!),
        bookingTime: toApiTime(time!),
        notes: notes.trim() || null,
      });
    },
    onSuccess: (booking) => {
      void refresh('bookings', 'vehicles');
      toast.success(t('bookingCreated'));
      router.replace({ pathname: '/customer/bookings/[id]', params: { id: booking.id! } });
    },
    onError: (e) => toast.error(e instanceof Error && e.message === 'MILEAGE_UPDATE_FAILED' ? t('failedToUpdateMileage') : errorMessage(e, t)),
  });

  if (vehicles.isPending) return <Screen title={t('bookAService')}><LoadingView /></Screen>;
  if ((vehicles.data ?? []).length === 0) {
    return (
      <Screen title={t('bookAService')}>
        <EmptyState icon="directions-car" message={t('addVehicleFirstToBook')} actionLabel={t('addVehicle')} onAction={() => router.replace('/customer/vehicles/add')} />
      </Screen>
    );
  }

  const submit = () => {
    setSubmitted(true);
    if (!vehicleId || !serviceId || !date || !time || !workshopId) {
      toast.show(t('fillAllRequired'));
      return;
    }
    if (needsMileage && parseMileage(mileage) == null) {
      toast.show(t('pleaseEnterCurrentMileage'));
      return;
    }
    book.mutate();
  };
  const err = (ok: unknown, key: string) => (submitted && !ok ? t(key) : null);

  return (
    <Screen title={t('bookAService')}>
      <ScrollView keyboardShouldPersistTaps="handled" contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 40 }}>
        <SectionHeader label={t('sectionVehicleService')} />
        <SelectField
          label={t('selectVehicle')}
          value={vehicleId}
          error={err(vehicleId, 'pleaseSelectVehicle')}
          options={(vehicles.data ?? []).map((v) => ({ value: v.id!, label: vehicleTitleWithYear(v) }))}
          onChange={(id) => {
            setVehicleId(id);
            const v = vehicles.data?.find((x) => x.id === id);
            if (v?.mileage != null) setMileage(formatMileageInput(String(v.mileage)));
          }}
        />
        <SelectField
          label={t('selectServiceCategory')}
          value={categoryId}
          error={err(categoryId, 'pleaseSelectServiceCategory')}
          options={categories.map((c) => ({ value: c.id!, label: localizeServiceCategory(c.name) }))}
          onChange={(id) => {
            setCategoryId(id);
            const inCategory = services.filter((s) => s.categoryId === id);
            // A single service is chosen for the user; otherwise they pick.
            setServiceId(inCategory.length === 1 ? inCategory[0]!.id! : null);
            if (!presetWorkshopId) setWorkshopId(null);
          }}
        />
        {categoryId && categoryServices.length > 1 ? (
          <SelectField
            label={t('selectService')}
            value={serviceId}
            error={err(serviceId, 'pleaseSelectService')}
            options={categoryServices.map((s) => ({ value: s.id!, label: localizeServiceName(s.name), subtitle: s.description ?? undefined }))}
            onChange={setServiceId}
          />
        ) : null}
        {needsMileage ? (
          <View>
            <AppTextField
              label={t('currentMileageLabel')}
              placeholder={t('currentMileageHint')}
              value={mileage}
              onChangeText={(v) => setMileage(formatMileageInput(v))}
              keyboardType="number-pad"
            />
            <FieldError message={submitted && parseMileage(mileage) == null ? t('pleaseEnterCurrentMileage') : null} />
          </View>
        ) : null}

        <SectionHeader label={t('sectionWorkshop')} />
        {presetWorkshopId ? (
          <Card>
            <Text weight={700}>{presetWorkshop.data?.name ?? t('loading')}</Text>
          </Card>
        ) : !categoryId ? (
          <Text style={{ color: colors.textMuted }}>{t('pleaseSelectServiceCategory')}</Text>
        ) : allWorkshops.isPending ? (
          <LoadingView />
        ) : (
          <View style={{ gap: 8 }}>
            <Text style={{ color: colors.textMuted }}>{t('recommendedForService', { service: localizeServiceName(service?.name ?? category?.name) })}</Text>
            {recommended.map((w) => (
              <PressScale
                key={w.id}
                profile="card"
                onPress={() => setWorkshopId(w.id!)}
                accessibilityRole="radio"
                accessibilityState={{ selected: workshopId === w.id }}
                style={{
                  borderRadius: 12,
                  borderWidth: 1,
                  padding: 12,
                  borderColor: workshopId === w.id ? colors.primary : colors.border,
                  backgroundColor: workshopId === w.id ? withAlpha(colors.primary, 0.1) : colors.card,
                }}
              >
                <Text weight={700}>{w.name}</Text>
                <RatingStars rating={w.ratingAverage ?? 0} size={14} />
              </PressScale>
            ))}
            {recommended.length === 0 ? <Text style={{ color: colors.textMuted }}>{t('noWorkshopResultsFound')}</Text> : null}
            <FieldError message={err(workshopId, 'pleaseChooseWorkshop')} />
          </View>
        )}

        <SectionHeader label={t('sectionSchedule')} />
        <DateTimeField
          mode="date"
          label={t('selectDate')}
          value={date}
          onChange={setDate}
          display={(d) => formatDate(toApiDate(d))}
          minimumDate={range.min}
          maximumDate={range.max}
          error={err(date, 'required')}
        />
        <DateTimeField mode="time" label={t('selectTime')} value={time} onChange={setTime} display={(d) => formatTime(toApiTime(d))} error={err(time, 'required')} />

        <SectionHeader label={t('sectionNotes')} />
        <AppTextField label={t('notesOptional')} placeholder={t('anySpecialRequests')} value={notes} onChangeText={setNotes} multiline />

        <View style={{ marginTop: 12 }}>
          <AppButton text={t('confirmBooking')} loading={book.isPending} onPress={submit} />
        </View>
      </ScrollView>
    </Screen>
  );
}

/**
 * Book a service: vehicle and category pills, the workshop (preset or picked
 * from recommendations), a strip of days, time slots from the workshop's
 * hours, notes, and the confirm button fixed at the bottom.
 * Port of create_booking_screen.dart: vehicle, service (category, then the
 * specific service), workshop (preset or recommended), date, time, notes.
 * Services that need mileage update the vehicle's mileage first.
 */
import { useMemo, useState, type ReactNode } from 'react';
import { ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { patchVehicleIdMileage, postBooking, useGetVehicle, useGetWorkshopId, useGetWorkshopSearch, type WorkshopDto } from '@warsha/api';
import {
  AppButton,
  AppTextField,
  BottomActionBar,
  Card,
  DateTimeField,
  Divider,
  EmptyState,
  FieldError,
  FilterRow,
  Icon,
  IconTile,
  LoadingView,
  PressScale,
  Screen,
  SelectField,
  Text,
  toast,
} from '@/components/ui';
import { Car, CheckCircle, Circle, NotePencil, Star, Storefront } from '@/components/ui/icons';
import i18n from '@/i18n';
import { localizeDigits } from '@/lib/locale';
import { errorMessage } from '@/lib/errors';
import { localizeServiceCategory, localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { raised } from '@/theme/elevation';
import { useServiceCatalog } from '../api';
import { categoryStyle } from '../components/categoryStyle';
import { bookingDateRange, hoursFor, timeSlots, toApiDate, toApiTime, type DayHours } from '../logic/bookings';
import { formatMileageInput, parseMileage, vehicleTitleWithYear } from '../logic/vehicles';
import { recommendWorkshops } from '../logic/workshops';
import { formatTime } from './shared';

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

  // With a workshop chosen up front, only what it offers (the API rejects the rest).
  const offered = useMemo(() => {
    const ids = presetWorkshop.data?.serviceIds;
    return presetWorkshopId && ids ? new Set(ids) : null;
  }, [presetWorkshopId, presetWorkshop.data]);
  const bookable = useMemo(() => (offered ? services.filter((s) => offered.has(s.id!)) : services), [services, offered]);
  const shownCategories = useMemo(() => categories.filter((c) => bookable.some((s) => s.categoryId === c.id)), [categories, bookable]);
  const categoryServices = useMemo(() => bookable.filter((s) => s.categoryId === categoryId), [bookable, categoryId]);
  const service = services.find((s) => s.id === serviceId);
  const needsMileage = !!service?.requiresMileage;
  const category = categories.find((c) => c.id === categoryId);
  const recommended = useMemo(() => {
    if (!category) return [];
    const wanted = new Set(serviceId ? [serviceId] : categoryServices.map((s) => s.id!));
    return recommendWorkshops(allWorkshops.data ?? [], wanted);
  }, [allWorkshops.data, category, serviceId, categoryServices]);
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
        <EmptyState icon={Car} message={t('addVehicleFirstToBook')} actionLabel={t('addVehicle')} onAction={() => router.replace('/customer/vehicles/add')} />
      </Screen>
    );
  }

  const submit = () => {
    setSubmitted(true);
    if (!vehicleId || !serviceId || !date || !time || !workshopId) {
      toast.show(t('fillAllRequired'));
      return;
    }
    // The free time picker (no published hours) can still land in the past today.
    const at = new Date(date.getFullYear(), date.getMonth(), date.getDate(), time.getHours(), time.getMinutes());
    if (at.getTime() <= Date.now()) {
      toast.show(t('pickFutureTime'));
      return;
    }
    if (needsMileage && parseMileage(mileage) == null) {
      toast.show(t('pleaseEnterCurrentMileage'));
      return;
    }
    book.mutate();
  };
  const err = (ok: unknown, key: string) => (submitted && !ok ? t(key) : null);

  // Slots come from the chosen workshop's published hours; without them, a free time picker.
  const workshopHours = presetWorkshopId ? presetWorkshop.data?.workingHours : allWorkshops.data?.find((w) => w.id === workshopId)?.workingHours;
  const slots = date ? timeSlots(workshopHours, date) : null;
  const pickedTime = time ? toApiTime(time) : null;
  const pickDate = (d: Date) => {
    setDate(d);
    // Keep the time only if it is still offered on the new day.
    const next = timeSlots(workshopHours, d);
    if (next && pickedTime && !next.includes(pickedTime)) setTime(null);
  };
  // Another workshop has other hours: keep the day only if it's open, and pick the time again.
  const pickWorkshop = (w: WorkshopDto) => {
    if (w.id === workshopId) return;
    setWorkshopId(w.id!);
    setTime(null);
    if (date && hoursFor(w.workingHours, date)?.isClosed) setDate(null);
  };
  const pickSlot = (hhmm: string) => {
    const [h, m] = hhmm.split(':').map(Number);
    setTime(new Date(2000, 0, 1, h, m));
  };
  const confirmLabel =
    date && time ? `${t('confirmBooking')} · ${date.toLocaleDateString(lang(), { weekday: 'short', day: 'numeric' })} ${formatTime(toApiTime(time))}` : t('confirmBooking');

  return (
    <Screen
      title={t('bookAService')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={confirmLabel} loading={book.isPending} onPress={submit} />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 24 }}>
        <Section title={t('sectionVehicleService')}>
          <SelectField
            label={t('selectVehicle')}
            value={vehicleId}
            icon={Car}
            error={err(vehicleId, 'pleaseSelectVehicle')}
            options={(vehicles.data ?? []).map((v) => ({ value: v.id!, label: vehicleTitleWithYear(v) }))}
            onChange={(id) => {
              setVehicleId(id);
              const v = vehicles.data?.find((x) => x.id === id);
              if (v?.mileage != null) setMileage(formatMileageInput(String(v.mileage)));
            }}
          />
          <View style={{ gap: 8 }}>
            <FieldLabel>{t('selectServiceCategory')}</FieldLabel>
            <FilterRow>
              {shownCategories.map((c) => (
                <CategoryPill
                  key={c.id}
                  name={c.name}
                  selected={c.id === categoryId}
                  onPress={() => {
                    setCategoryId(c.id!);
                    const inCategory = bookable.filter((s) => s.categoryId === c.id);
                    // A single service is chosen for the user; otherwise they pick.
                    setServiceId(inCategory.length === 1 ? inCategory[0]!.id! : null);
                    if (!presetWorkshopId) setWorkshopId(null);
                  }}
                />
              ))}
            </FilterRow>
            <FieldError message={err(categoryId, 'pleaseSelectServiceCategory')} />
          </View>
          {categoryId && categoryServices.length > 1 ? (
            <SelectField
              label={t('selectService')}
              value={serviceId}
              error={err(serviceId, 'pleaseSelectService')}
              options={categoryServices.map((s) => ({ value: s.id!, label: localizeServiceName(s.name), subtitle: s.description ?? undefined }))}
              onChange={(id) => {
                setServiceId(id);
                // A workshop picked for another service may not offer this one.
                if (!presetWorkshopId) setWorkshopId(null);
              }}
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
                suffix={<Text style={{ color: colors.textSecondary, fontSize: 17 }}>{t('km')}</Text>}
              />
              <FieldError message={submitted && parseMileage(mileage) == null ? t('pleaseEnterCurrentMileage') : null} />
            </View>
          ) : null}
        </Section>

        <Section title={t('sectionWorkshop')}>
          {presetWorkshopId ? (
            <Card>
              <View className="flex-row items-center" style={{ gap: 12 }}>
                <IconTile icon={Storefront} />
                <Text variant="headline" style={{ flex: 1 }}>
                  {presetWorkshop.data?.name ?? t('loading')}
                </Text>
              </View>
            </Card>
          ) : !categoryId ? (
            <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{t('pleaseSelectServiceCategory')}</Text>
          ) : allWorkshops.isPending ? (
            <LoadingView />
          ) : (
            <View style={{ gap: 8 }}>
              <Text style={{ color: colors.textSecondary, fontSize: 14 }}>
                {t('recommendedForService', { service: localizeServiceName(service?.name ?? category?.name) })}
              </Text>
              {recommended.length ? (
                <Card padding={0}>
                  {recommended.map((w, i) => {
                    const selected = workshopId === w.id;
                    return (
                      <View key={w.id} style={{ paddingHorizontal: 16 }}>
                        {i > 0 ? <Divider /> : null}
                        <PressScale
                          haptic={false}
                          onPress={() => pickWorkshop(w)}
                          accessibilityRole="radio"
                          accessibilityState={{ selected }}
                          style={{ flexDirection: 'row', alignItems: 'center', gap: 12, paddingVertical: 14 }}
                        >
                          <View style={{ flex: 1 }}>
                            <Text variant="headline">{w.name}</Text>
                            <View className="flex-row items-center" style={{ gap: 4, marginTop: 2 }}>
                              <Icon icon={Star} size={14} weight="fill" color={colors.textPrimary} />
                              <Text style={{ fontSize: 14, color: colors.textSecondary }}>
                                {localizeDigits((w.ratingAverage ?? 0).toFixed(1))} ({localizeDigits(w.reviewCount ?? 0)})
                              </Text>
                            </View>
                          </View>
                          <Icon icon={selected ? CheckCircle : Circle} size={28} weight={selected ? 'fill' : 'regular'} color={selected ? colors.textPrimary : colors.textTertiary} />
                        </PressScale>
                      </View>
                    );
                  })}
                </Card>
              ) : (
                <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{t('noWorkshopResultsFound')}</Text>
              )}
              <FieldError message={err(workshopId, 'pleaseChooseWorkshop')} />
            </View>
          )}
        </Section>

        <Section title={t('selectDate')} aside={monthLabel(date ?? range.min)}>
          <DayStrip range={range} value={date} hours={workshopHours} onChange={pickDate} />
          <FieldError message={err(date, 'required')} />
        </Section>

        <Section title={t('selectTime')}>
          {slots ? (
            slots.length ? (
              <View className="flex-row flex-wrap" style={{ gap: 10 }}>
                {slots.map((s) => (
                  <SlotButton key={s} label={formatTime(s)} selected={s === pickedTime} onPress={() => pickSlot(s)} />
                ))}
              </View>
            ) : (
              <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{t('dayClosed')}</Text>
            )
          ) : (
            <DateTimeField mode="time" label={t('selectTime')} value={time} onChange={setTime} display={(d) => formatTime(toApiTime(d))} />
          )}
          <FieldError message={err(time, 'required')} />
        </Section>

        <AppTextField label={t('notesOptional')} placeholder={t('anySpecialRequests')} value={notes} onChangeText={setNotes} multiline icon={NotePencil} />
      </View>
    </Screen>
  );
}

function Section({ title, aside, children }: { title: string; aside?: string; children: ReactNode }) {
  const { colors } = useTheme();
  return (
    <View style={{ gap: 12 }}>
      <View className="flex-row items-baseline" style={{ gap: 8 }}>
        <Text variant="title2" accessibilityRole="header" style={{ flex: 1 }}>
          {title}
        </Text>
        {aside ? <Text style={{ color: colors.textSecondary, fontSize: 14 }}>{aside}</Text> : null}
      </View>
      {children}
    </View>
  );
}

function FieldLabel({ children }: { children: string }) {
  const { colors } = useTheme();
  return (
    <Text variant="subhead" weight={600} style={{ color: colors.textSecondary }}>
      {children}
    </Text>
  );
}

function CategoryPill({ name, selected, onPress }: { name?: string | null; selected: boolean; onPress: () => void }) {
  const { colors, scheme } = useTheme();
  const style = categoryStyle(name, scheme);
  return (
    <PressScale
      onPress={onPress}
      accessibilityRole="radio"
      accessibilityState={{ selected }}
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: 8,
        minHeight: 42,
        paddingHorizontal: 16,
        borderRadius: 999,
        backgroundColor: selected ? colors.primary : colors.card,
        ...(selected ? null : raised(scheme, 'control')),
      }}
    >
      <Icon icon={style.icon} size={18} weight="fill" color={selected ? colors.onPrimary : (style.color ?? colors.textPrimary)} />
      <Text weight={600} style={{ fontSize: 16, color: selected ? colors.onPrimary : colors.textPrimary }}>
        {localizeServiceCategory(name)}
      </Text>
    </PressScale>
  );
}

const lang = () => (i18n.language === 'ar' ? 'ar-EG' : 'en-GB');
const monthLabel = (d: Date) => d.toLocaleDateString(lang(), { month: 'long', year: 'numeric' });

/** The booking window as a row of day tiles; days the workshop is closed are dimmed and disabled. */
function DayStrip({ range, value, hours, onChange }: { range: { min: Date; max: Date }; value: Date | null; hours?: DayHours[] | null; onChange: (d: Date) => void }) {
  const { t } = useTranslation();
  const { colors, scheme } = useTheme();
  const days = useMemo(() => {
    const out: Date[] = [];
    for (const d = new Date(range.min); d <= range.max; d.setDate(d.getDate() + 1)) out.push(new Date(d));
    return out;
  }, [range]);
  const selectedKey = value ? toApiDate(value) : null;
  return (
    <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ marginHorizontal: -20 }} contentContainerStyle={{ paddingHorizontal: 20, paddingVertical: 4, gap: 10 }}>
      {days.map((d) => {
        const key = toApiDate(d);
        const closed = !!hoursFor(hours, d)?.isClosed;
        const selected = key === selectedKey;
        const fg = selected ? colors.onPrimary : closed ? colors.textTertiary : colors.textPrimary;
        return (
          <PressScale
            key={key}
            disabled={closed}
            onPress={() => onChange(d)}
            accessibilityRole="radio"
            accessibilityState={{ selected, disabled: closed }}
            accessibilityLabel={d.toLocaleDateString(lang(), { weekday: 'long', day: 'numeric', month: 'long' })}
            style={{
              width: 64,
              paddingVertical: 12,
              borderRadius: 18,
              alignItems: 'center',
              gap: 4,
              backgroundColor: selected ? colors.primary : closed ? 'transparent' : colors.card,
              ...(selected || closed ? null : raised(scheme, 'control')),
            }}
          >
            <Text style={{ fontSize: 13, color: selected ? colors.onPrimary : colors.textSecondary }} numberOfLines={1}>
              {closed ? t('closed') : d.toLocaleDateString(lang(), { weekday: 'short' })}
            </Text>
            <Text weight={700} style={{ fontSize: 22, lineHeight: 28, color: fg }}>
              {localizeDigits(d.getDate())}
            </Text>
          </PressScale>
        );
      })}
    </ScrollView>
  );
}

function SlotButton({ label, selected, onPress }: { label: string; selected: boolean; onPress: () => void }) {
  const { colors, scheme } = useTheme();
  return (
    <PressScale
      onPress={onPress}
      accessibilityRole="radio"
      accessibilityState={{ selected }}
      style={{
        width: '31%',
        flexGrow: 1,
        minHeight: 48,
        borderRadius: 16,
        alignItems: 'center',
        justifyContent: 'center',
        backgroundColor: selected ? colors.primary : colors.card,
        ...(selected ? null : raised(scheme, 'control')),
      }}
    >
      <Text weight={600} style={{ fontSize: 16, color: selected ? colors.onPrimary : colors.textPrimary }}>
        {label}
      </Text>
    </PressScale>
  );
}

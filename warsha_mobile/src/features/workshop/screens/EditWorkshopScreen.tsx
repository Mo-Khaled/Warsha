/**
 * Create or edit the owner's workshop: the photo as a wide card on top, then
 * name and description, phone numbers, address and location, services
 * (create only) and car brands as pills, save in the bottom bar. Logic is
 * the port of edit_workshop_screen.dart.
 * Name, description, phone numbers (with landline area codes), address,
 * location, photo, service categories (create only, the update endpoint
 * has no services field) and car brands.
 */
import { useMemo, useState } from 'react';
import { Switch, View } from 'react-native';
import { Image } from 'expo-image';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { postWorkshop, postWorkshopIdPhotos, putWorkshopId, useGetLookupBrands, useGetLookupLandlineAreaCodes, type WorkshopDto } from '@warsha/api';
import {
  AppButton,
  AppTextField,
  Badge,
  BottomActionBar,
  Card,
  Chip,
  confirmSheet,
  ErrorView,
  FieldError,
  Icon,
  IconTile,
  ListGroup,
  ListRow,
  LoadingView,
  PressScale,
  Screen,
  SectionHeader,
  SelectField,
  Text,
  toast,
} from '@/components/ui';
import { Camera, CameraPlus, Car, NavigationArrow, Plus, Trash, X } from '@/components/ui/icons';
import { originFor } from '@/lib/brandOrigin';
import { errorMessage } from '@/lib/errors';
import { captureLocation, reverseGeocode } from '@/lib/location';
import { localizeDigits } from '@/lib/locale';
import { localizeServiceCategory } from '@/lib/lookupLocalizations';
import { asBlob, pickPhoto, type PickedFile } from '@/lib/photo';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import type { LatLng } from '@/features/customer/logic/workshops';
import { useServiceCatalog } from '@/features/customer/api';
import { useMyWorkshop } from '../api';
import {
  buildPhoneNumbers,
  isCategorySelected,
  newPhoneEntry,
  optional,
  PHONE_TYPES,
  phoneEntriesFrom,
  servicesByCategory,
  toggleCategory,
  validateWorkshopSelections,
  type PhoneEntry,
} from '../logic';

export function EditWorkshopScreen() {
  const { t } = useTranslation();
  const workshop = useMyWorkshop();
  if (workshop.isPending) return <Screen title={t('editWorkshop')}><LoadingView /></Screen>;
  if (workshop.isError) return <Screen title={t('editWorkshop')}><ErrorView error={workshop.error} onRetry={() => void workshop.refetch()} /></Screen>;
  return <WorkshopForm key={workshop.data?.id ?? 'new'} existing={workshop.data} />;
}

function WorkshopForm({ existing }: { existing: WorkshopDto | null }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const isCreate = existing == null;

  const [fields, setFields] = useState({
    name: existing?.name ?? '',
    description: existing?.description ?? '',
    city: existing?.city ?? '',
    street: existing?.street ?? '',
    postalCode: existing?.postalCode ?? '',
    landmark: existing?.landmark ?? '',
    mapsUrl: existing?.mapsUrl ?? '',
  });
  const [phones, setPhones] = useState<PhoneEntry[]>(() => phoneEntriesFrom(existing));
  const [serviceIds, setServiceIds] = useState(() => new Set(existing?.serviceIds ?? []));
  const [brandIds, setBrandIds] = useState(() => new Set(existing?.brandIds ?? []));
  const [servesAllBrands, setServesAllBrands] = useState(existing?.servesAllBrands ?? false);
  const [photo, setPhoto] = useState<PickedFile | null>(null);
  const [detected, setDetected] = useState<{ position: LatLng; address: string | null } | null>(null);
  const [locationError, setLocationError] = useState<string>();
  const [submitted, setSubmitted] = useState(false);

  const set = (k: keyof typeof fields) => (v: string) => setFields((f) => ({ ...f, [k]: v }));
  const required = (v: string) => (submitted && !v.trim() ? t('required') : undefined);
  const onError = (e: unknown) => toast.error(errorMessage(e, t));

  const detect = useMutation({
    mutationFn: async () => {
      const position = await captureLocation();
      if (!position) throw new Error('location');
      return { position, address: await reverseGeocode(position) };
    },
    onMutate: () => setLocationError(undefined),
    onSuccess: setDetected,
    onError: () => setLocationError(t('locationUpdateFailed')),
  });

  /** Edit mode: save the current position straight away (Flutter's "Update location"). */
  const updateLocation = useMutation({
    mutationFn: async () => {
      const position = await captureLocation();
      if (!position) throw new Error('location');
      await putWorkshopId(existing!.id!, { latitude: position.latitude, longitude: position.longitude });
    },
    onSuccess: () => {
      void refresh('workshop');
      toast.success(t('workshopSaved'));
    },
    onError: (e) => toast.error(e instanceof Error && e.message === 'location' ? t('locationUpdateFailed') : errorMessage(e, t)),
  });

  const save = useMutation({
    mutationFn: async () => {
      const common = {
        name: fields.name.trim(),
        description: optional(fields.description),
        city: fields.city.trim(),
        street: fields.street.trim(),
        postalCode: optional(fields.postalCode),
        landmark: optional(fields.landmark),
        mapsUrl: optional(fields.mapsUrl),
        phoneNumbers: buildPhoneNumbers(phones),
        brandIds: [...brandIds],
        servesAllBrands,
      };
      let id = existing?.id;
      let warning: string | null = null;
      if (isCreate) {
        const position = detected?.position ?? (await captureLocation());
        // Flutter sent 0,0 when the location was unknown; leave it empty instead
        // and tell the owner (the dashboard also shows a "missing location" banner).
        if (!position) warning = t('locationUnavailable');
        const created = await postWorkshop({ ...common, serviceIds: [...serviceIds], latitude: position?.latitude ?? null, longitude: position?.longitude ?? null });
        id = created.id;
      } else {
        await putWorkshopId(id!, common);
      }
      // The workshop is saved; a photo failure is only a warning.
      if (photo && id) {
        try {
          await postWorkshopIdPhotos(id, { File: asBlob(photo) });
        } catch (e) {
          warning = errorMessage(e, t);
        }
      }
      return warning;
    },
    onSuccess: (warning) => {
      void refresh('workshop');
      if (warning) toast.error(warning);
      else toast.success(t('workshopSaved'));
      if (!isCreate) return router.back();
      void confirmSheet({
        title: t('setWorkingHoursPromptTitle'),
        message: t('setWorkingHoursPromptMessage'),
        confirmLabel: t('setWorkingHoursNow'),
        cancelLabel: t('skip'),
      }).then((ok) => (ok ? router.replace('/workshop/working-hours') : router.back()));
    },
    onError,
  });

  const submit = () => {
    setSubmitted(true);
    const missing = !fields.name.trim() || !fields.city.trim() || !fields.street.trim() || phones.some((p) => !p.number.trim());
    if (missing) return toast.show(t('required'));
    const selectionError = validateWorkshopSelections({ isCreate, serviceIds, brandIds, servesAllBrands });
    if (selectionError) return toast.error(t(selectionError));
    save.mutate();
  };

  const choosePhoto = async () => {
    try {
      const file = await pickPhoto(t('workshopPhoto'));
      if (file) setPhoto(file);
    } catch {
      toast.error(t('vehiclePhotoPickFailed'));
    }
  };

  const currentPhoto = photo?.uri ?? existing?.photos?.[0];
  const busy = save.isPending;

  return (
    <Screen
      title={isCreate ? t('createWorkshop') : t('editWorkshop')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={isCreate ? t('createWorkshop') : t('saveChanges')} loading={busy} onPress={submit} />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 16 }}>
        <PressScale profile="card" onPress={() => void choosePhoto()} accessibilityRole="button" accessibilityLabel={currentPhoto ? t('changeLabel') : t('addPhoto')}>
          {currentPhoto ? (
            <Image source={{ uri: currentPhoto }} style={{ width: '100%', aspectRatio: 2, borderRadius: 22 }} contentFit="cover" accessibilityIgnoresInvertColors />
          ) : (
            <View style={{ width: '100%', aspectRatio: 2, borderRadius: 22, backgroundColor: colors.card, alignItems: 'center', justifyContent: 'center', gap: 8 }}>
              <IconTile icon={CameraPlus} size={56} />
              <Text weight={600} style={{ fontSize: 16 }}>
                {t('addPhoto')}
              </Text>
              <Text style={{ color: colors.textSecondary, fontSize: 13, textAlign: 'center', paddingHorizontal: 24 }}>{t('workshopPhotoHint')}</Text>
            </View>
          )}
        </PressScale>
        {currentPhoto ? (
          <View className="flex-row" style={{ gap: 10, marginTop: -4 }}>
            <View style={{ flex: 1 }}>
              <AppButton variant="neutral" size="small" icon={Camera} text={t('changeLabel')} onPress={() => void choosePhoto()} />
            </View>
            {photo ? (
              <View style={{ flex: 1 }}>
                <AppButton variant="destructive" size="small" icon={Trash} text={t('removeLabel')} onPress={() => setPhoto(null)} />
              </View>
            ) : null}
          </View>
        ) : null}

        <AppTextField label={t('workshopName')} value={fields.name} onChangeText={set('name')} error={required(fields.name)} />
        <AppTextField label={t('workshopDescription')} value={fields.description} onChangeText={set('description')} multiline />

        <SectionHeader label={t('phoneNumbersLabel')} />
        <PhoneList phones={phones} onChange={setPhones} submitted={submitted} />

        <SectionHeader label={t('address')} />
        <AppTextField label={t('cityLabel')} value={fields.city} onChangeText={set('city')} error={required(fields.city)} />
        <AppTextField label={t('streetLabel')} value={fields.street} onChangeText={set('street')} error={required(fields.street)} />
        <AppTextField label={t('postalCodeOptional')} value={fields.postalCode} onChangeText={set('postalCode')} keyboardType="number-pad" />
        <AppTextField label={t('landmarkOptional')} value={fields.landmark} onChangeText={set('landmark')} />
        <AppTextField label={t('mapsLinkOptional')} value={fields.mapsUrl} onChangeText={set('mapsUrl')} keyboardType="url" autoCapitalize="none" autoCorrect={false} />

        {isCreate ? (
          <View style={{ gap: 6 }}>
            <AppButton
              variant="outline"
              icon={NavigationArrow}
              loading={detect.isPending}
              text={detected ? `${t('locationDetected')}: ${detected.address ?? `${detected.position.latitude.toFixed(5)}, ${detected.position.longitude.toFixed(5)}`}` : t('detectMyLocation')}
              onPress={() => detect.mutate()}
            />
            <FieldError message={locationError} />
          </View>
        ) : (
          <AppButton variant="outline" icon={NavigationArrow} loading={updateLocation.isPending} text={t('updateLocation')} onPress={() => updateLocation.mutate()} />
        )}

        {isCreate ? <ServicesPicker selected={serviceIds} onChange={setServiceIds} /> : null}
        <BrandsPicker selected={brandIds} onChange={setBrandIds} servesAll={servesAllBrands} onServesAllChange={setServesAllBrands} />
      </View>
    </Screen>
  );
}

function PhoneList({ phones, onChange, submitted }: { phones: PhoneEntry[]; onChange: (p: PhoneEntry[]) => void; submitted: boolean }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const areaCodes = useGetLookupLandlineAreaCodes({ query: { staleTime: Infinity } });
  const codeOptions = useMemo(() => (areaCodes.data ?? []).map((c) => ({ value: c, label: localizeDigits(c) })), [areaCodes.data]);
  const update = (key: string, patch: Partial<PhoneEntry>) => onChange(phones.map((p) => (p.key === key ? { ...p, ...patch } : p)));

  return (
    <View style={{ gap: 12 }}>
      {phones.map((p) => (
        <Card key={p.key} style={{ gap: 12 }}>
          <View className="flex-row items-center" style={{ gap: 6, flexWrap: 'wrap' }}>
            {PHONE_TYPES.map((type) => (
              <Chip key={type} label={t(`phoneType${type}`)} selected={p.type === type} onPress={() => update(p.key, { type })} />
            ))}
            {phones.length > 1 ? (
              <PressScale haptic={false} onPress={() => onChange(phones.filter((x) => x.key !== p.key))} accessibilityLabel={t('removeNumber')} hitSlop={8} style={{ marginStart: 'auto', padding: 6 }}>
                <Icon icon={X} size={20} color={colors.textSecondary} />
              </PressScale>
            ) : null}
          </View>
          <View className="flex-row" style={{ gap: 10 }}>
            {p.type === 'LANDLINE' && codeOptions.length ? (
              <View style={{ width: 110 }}>
                <SelectField label={t('areaCodeLabel')} value={p.areaCode} options={codeOptions} onChange={(areaCode) => update(p.key, { areaCode })} />
              </View>
            ) : null}
            <View style={{ flex: 1 }}>
              <AppTextField
                label={p.type === 'LANDLINE' ? t('localNumber') : t('numberLabel')}
                value={p.number}
                onChangeText={(number) => update(p.key, { number })}
                keyboardType="phone-pad"
                error={submitted && !p.number.trim() ? t('required') : undefined}
              />
            </View>
          </View>
        </Card>
      ))}
      <View style={{ alignSelf: 'flex-start' }}>
        <AppButton variant="neutral" size="small" icon={Plus} text={t('addAnotherNumber')} onPress={() => onChange([...phones, newPhoneEntry()])} />
      </View>
    </View>
  );
}

function ServicesPicker({ selected, onChange }: { selected: Set<string>; onChange: (s: Set<string>) => void }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const { categories, services, isPending } = useServiceCatalog();
  const byCategory = useMemo(() => servicesByCategory(services), [services]);
  const selectedCount = categories.filter((c) => isCategorySelected(byCategory.get(c.id ?? ''), selected)).length;

  return (
    <View style={{ gap: 10 }}>
      <View className="flex-row items-center" style={{ gap: 8 }}>
        <Text variant="title" weight={700} style={{ flex: 1 }}>
          {t('services')}
        </Text>
        {selectedCount > 0 ? (
          <>
            <Badge label={localizeDigits(t('servicesSelectedCount', { count: selectedCount }))} tone="filled" size="small" />
            <PressScale haptic={false} onPress={() => onChange(new Set())} accessibilityRole="button" style={{ padding: 4 }}>
              <Text weight={600} style={{ color: colors.textSecondary, fontSize: 14, textDecorationLine: 'underline' }}>
                {t('clearSelection')}
              </Text>
            </PressScale>
          </>
        ) : null}
      </View>
      <Text style={{ color: colors.textSecondary, fontSize: 14 }}>{t('servicesPickHint')}</Text>
      {isPending ? (
        <LoadingView />
      ) : (
        <View className="flex-row" style={{ flexWrap: 'wrap', gap: 8 }}>
          {categories.map((c) => {
            const ids = byCategory.get(c.id ?? '');
            return <Chip key={c.id} label={localizeServiceCategory(c.name)} selected={isCategorySelected(ids, selected)} onPress={() => onChange(toggleCategory(ids, selected))} />;
          })}
        </View>
      )}
    </View>
  );
}

function BrandsPicker({
  selected,
  onChange,
  servesAll,
  onServesAllChange,
}: {
  selected: Set<string>;
  onChange: (s: Set<string>) => void;
  servesAll: boolean;
  onServesAllChange: (v: boolean) => void;
}) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const brands = useGetLookupBrands({ query: { staleTime: 10 * 60_000 } });
  const [origin, setOrigin] = useState<string>('ALL');
  const list = brands.data ?? [];
  const origins = [...new Set(list.map((b) => originFor(b.name ?? '')))].sort();
  const visible = origin === 'ALL' ? list : list.filter((b) => originFor(b.name ?? '') === origin);

  const toggle = (id: string) => {
    const next = new Set(selected);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    onChange(next);
  };

  return (
    <View style={{ gap: 10 }}>
      <Text variant="title" weight={700}>
        {t('carBrands')}
      </Text>
      <Text style={{ color: colors.textSecondary, fontSize: 14 }}>{t('carBrandsHint')}</Text>
      <ListGroup>
        <ListRow
          icon={Car}
          title={t('generalWorkshop')}
          right={
            <Switch
              value={servesAll}
              onValueChange={onServesAllChange}
              trackColor={{ true: colors.accent, false: colors.cardHighlightStrong }}
              accessibilityLabel={t('generalWorkshop')}
            />
          }
        />
      </ListGroup>
      {!servesAll ? (
        brands.isPending ? (
          <LoadingView />
        ) : (
          <>
            {origins.length > 1 ? (
              <SelectField
                label={t('filterByOrigin')}
                value={origin}
                options={[{ value: 'ALL', label: t('all') }, ...origins.map((o) => ({ value: o, label: t(`origin${o}`) }))]}
                onChange={setOrigin}
              />
            ) : null}
            <View className="flex-row" style={{ flexWrap: 'wrap', gap: 8 }}>
              {visible.map((b) => (
                <Chip key={b.id} label={b.name ?? ''} selected={selected.has(b.id ?? '')} onPress={() => toggle(b.id ?? '')} />
              ))}
            </View>
          </>
        )
      ) : null}
    </View>
  );
}

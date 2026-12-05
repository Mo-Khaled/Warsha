/**
 * Add / edit vehicle: brand and model, year and mileage side by side, the
 * transmission as a segmented control, colour swatches, plate-type chips and
 * the real-plate input; save and the photo button float at the bottom.
 * Logic is the port of add_edit_vehicle_screen.dart and
 * vehicle_form_cubit.dart. Editing can only change colour, transmission,
 * mileage, photo, and the plate if none was set (the backend locks the rest).
 */
import { Children, useState, type ReactNode } from 'react';
import { ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { Image } from 'expo-image';
import {
  deleteVehicleIdPhoto,
  postVehicle,
  postVehicleIdPhoto,
  putVehicleId,
  useGetLookupBrands,
  useGetLookupBrandsBrandIdModels,
  useGetLookupColors,
  useGetLookupTransmissionTypes,
  useGetVehicleId,
  type VehicleDto,
} from '@warsha/api';
import {
  AppButton,
  AppTextField,
  BottomActionBar,
  BrandLogo,
  Card,
  ErrorView,
  FieldError,
  Icon,
  IconTile,
  LoadingView,
  PlateInput,
  PressScale,
  RoundButton,
  Screen,
  SegmentedControl,
  SelectField,
  Text,
  toast,
} from '@/components/ui';
import { CameraPlus, Lock, Trash } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { localizeColor, localizeTransmission } from '@/lib/lookupLocalizations';
import { asBlob, pickPhoto, type PickedFile } from '@/lib/photo';
import { refresh } from '@/lib/refresh';
import { withAlpha } from '@/theme/color';
import { raised } from '@/theme/elevation';
import { useTheme } from '@/theme/ThemeProvider';
import {
  buildPlateNumber,
  formatMileageInput,
  modelYears,
  parseMileage,
  PLATE_BAND_COLOR,
  PLATE_TYPE_LABEL_KEY,
  PLATE_TYPES,
  sanitizePlateDigits,
  sanitizePlateLetters,
  validatePlate,
  vehicleDisplayName,
  type PlateType,
} from '../logic/vehicles';

const LOOKUP_STALE = { query: { staleTime: 10 * 60_000 } };

export function AddVehicleScreen() {
  return <VehicleForm />;
}

export function EditVehicleScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const vehicle = useGetVehicleId(id);
  if (vehicle.isPending) return <Screen title={t('editVehicle')}><LoadingView /></Screen>;
  if (vehicle.isError) return <Screen title={t('editVehicle')}><ErrorView error={vehicle.error} onRetry={() => void vehicle.refetch()} /></Screen>;
  return <VehicleForm editing={vehicle.data} />;
}

function VehicleForm({ editing }: { editing?: VehicleDto }) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const isEdit = !!editing;
  const canSetPlate = !isEdit || !editing.plateNumber;

  const [brandId, setBrandId] = useState<string | null>(null);
  const [modelId, setModelId] = useState<string | null>(null);
  const [year, setYear] = useState<number | null>(null);
  const [colorId, setColorId] = useState<string | null>(editing?.colorId ?? null);
  const [transmissionId, setTransmissionId] = useState<string | null>(editing?.transmissionTypeId ?? null);
  const [mileage, setMileage] = useState(editing?.mileage != null ? formatMileageInput(String(editing.mileage)) : '');
  const [plateType, setPlateType] = useState<PlateType>('PRIVATE');
  const [plateLetters, setPlateLetters] = useState('');
  const [plateNumbers, setPlateNumbers] = useState('');
  const [plateTouched, setPlateTouched] = useState(false);
  const [photo, setPhoto] = useState<PickedFile | null>(null);
  const [removeExistingPhoto, setRemoveExistingPhoto] = useState(false);
  const [submitted, setSubmitted] = useState(false);

  const brands = useGetLookupBrands(LOOKUP_STALE);
  const models = useGetLookupBrandsBrandIdModels(brandId ?? '', { query: { enabled: !!brandId, staleTime: 10 * 60_000 } });
  const lookupColors = useGetLookupColors(LOOKUP_STALE);
  const transmissions = useGetLookupTransmissionTypes(LOOKUP_STALE);

  const ar = i18n.language === 'ar';
  const name = (o: { name?: string | null; nameAr?: string | null }) => (ar && o.nameAr) || o.name || '';
  const plateError = plateTouched ? validatePlate(plateLetters, plateNumbers) : null;
  const mileageValue = parseMileage(mileage);

  const save = useMutation({
    mutationFn: async () => {
      const plateNumber = canSetPlate ? buildPlateNumber(plateLetters, plateNumbers) : undefined;
      const saved = isEdit
        ? await putVehicleId(editing.id!, {
            colorId,
            transmissionTypeId: transmissionId,
            mileage: mileageValue,
            ...(canSetPlate ? { plateNumber } : {}),
          })
        : await postVehicle({
            brandId: brandId!,
            modelId: modelId!,
            year: year!,
            plateNumber,
            colorId,
            transmissionTypeId: transmissionId!,
            mileage: mileageValue ?? 0,
          });
      // The vehicle is saved; a photo failure is only a warning (as in Flutter).
      let warning: string | null = null;
      try {
        if (photo) await postVehicleIdPhoto(saved.id!, { File: asBlob(photo) });
        else if (removeExistingPhoto) await deleteVehicleIdPhoto(saved.id!);
      } catch (e) {
        warning = errorMessage(e, t);
      }
      return warning;
    },
    onSuccess: (warning) => {
      void refresh('vehicles');
      if (warning) toast.error(warning);
      else toast.success(t('vehicleSaved'));
      router.back();
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const submit = () => {
    setSubmitted(true);
    const missing = isEdit ? mileageValue == null : !brandId || !modelId || !year || !transmissionId || mileageValue == null;
    if (missing) {
      toast.show(isEdit ? t('pleaseEnterCurrentMileage') : t('fillVehicleRequiredFields'));
      return;
    }
    if (canSetPlate) {
      setPlateTouched(true);
      const err = validatePlate(plateLetters, plateNumbers);
      if (err) {
        toast.error(t(err).replace(/\n/g, ' '));
        return;
      }
    }
    save.mutate();
  };

  const choosePhoto = async () => {
    try {
      const file = await pickPhoto(t('vehiclePhotoLabel'));
      if (file) {
        setPhoto(file);
        setRemoveExistingPhoto(false);
      }
    } catch {
      toast.error(t('vehiclePhotoPickFailed'));
    }
  };

  const required = (v: unknown) => (submitted && !v ? t('required') : null);
  const currentPhoto = photo?.uri ?? (!removeExistingPhoto ? editing?.imageUrl : null);

  const brandOptions = (brands.data ?? []).map((b) => ({
    value: b.id!,
    label: name(b),
    left: <BrandLogo brandName={b.name ?? ''} logoUrl={b.logoUrl} size={28} radius={14} />,
  }));
  const yearField = (
    <SelectField
      label={t('year')}
      value={year}
      error={required(year)}
      options={modelYears().map((y) => ({ value: y, label: localizeDigits(y) }))}
      onChange={setYear}
    />
  );
  const mileageField = (
    <View>
      <AppTextField
        label={t('mileage')}
        value={mileage}
        onChangeText={(v) => setMileage(formatMileageInput(v))}
        keyboardType="number-pad"
        suffix={<Text style={{ color: colors.textSecondary, fontSize: 17 }}>{t('km')}</Text>}
      />
      <FieldError message={submitted && mileageValue == null ? t('pleaseEnterCurrentMileage') : null} />
    </View>
  );

  return (
    <Screen
      title={isEdit ? t('editVehicle') : t('addVehicle')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <View className="flex-row items-center" style={{ gap: 10 }}>
            <View style={{ flex: 1 }}>
              <AppButton text={isEdit ? t('saveChanges') : t('saveVehicle')} loading={save.isPending} onPress={submit} />
            </View>
            <RoundButton icon={CameraPlus} size={52} onPress={() => void choosePhoto()} accessibilityLabel={currentPhoto ? t('changePhoto') : t('addPhoto')} />
          </View>
        </BottomActionBar>
      }
    >
      <View style={{ gap: 20 }}>
        {isEdit ? (
          <>
            <Card>
              <View className="flex-row items-center" style={{ gap: 12 }}>
                <IconTile icon={Lock} />
                <View style={{ flex: 1 }}>
                  <Text variant="headline">{vehicleDisplayName(editing)}</Text>
                  <Text style={{ color: colors.textSecondary, fontSize: 14, marginTop: 2 }}>
                    {localizeDigits(editing.year ?? '')} · {t('immutableVehicleFieldsTooltip')}
                  </Text>
                </View>
              </View>
            </Card>
            {mileageField}
          </>
        ) : (
          <>
            <Row>
              <SelectField
                label={t('brand')}
                value={brandId}
                searchable
                error={required(brandId)}
                options={brandOptions}
                onChange={(id) => {
                  setBrandId(id);
                  setModelId(null);
                }}
              />
              <SelectField
                label={t('model')}
                value={modelId}
                searchable
                disabled={!brandId}
                placeholder={brandId ? undefined : t('selectBrandFirst')}
                error={required(modelId)}
                options={(models.data ?? []).map((m) => ({ value: m.id!, label: name(m) }))}
                onChange={setModelId}
              />
            </Row>
            <Row>
              {yearField}
              {mileageField}
            </Row>
          </>
        )}

        {transmissions.data?.length ? (
          <View style={{ gap: 8 }}>
            <FieldLabel>{t('transmissionType')}</FieldLabel>
            <SegmentedControl
              options={transmissions.data.map((x) => [x.id!, localizeTransmission(x.name)] as const)}
              value={transmissionId ?? ''}
              onChange={setTransmissionId}
            />
            <FieldError message={isEdit ? null : required(transmissionId)} />
          </View>
        ) : null}

        {lookupColors.data?.length ? (
          <View style={{ gap: 8 }}>
            <FieldLabel>{`${t('color')} (${t('optionalLabel')})`}</FieldLabel>
            <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ marginHorizontal: -20 }} contentContainerStyle={{ paddingHorizontal: 18, gap: 2 }}>
              {lookupColors.data.map((c) => (
                <ColorSwatch key={c.id} label={localizeColor(c.name, c.nameAr)} hex={c.hexValue} selected={c.id === colorId} onPress={() => setColorId(c.id!)} />
              ))}
            </ScrollView>
          </View>
        ) : null}

        {canSetPlate ? (
          <View style={{ gap: 10 }}>
            <FieldLabel>{`${t('licensePlateLabel')} (${t('optionalLabel')})`}</FieldLabel>
            <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ marginHorizontal: -20 }} contentContainerStyle={{ paddingHorizontal: 20, paddingVertical: 4, gap: 8 }}>
              {PLATE_TYPES.map((p) => (
                <PlateTypeChip key={p} label={t(PLATE_TYPE_LABEL_KEY[p])} band={PLATE_BAND_COLOR[p]} selected={p === plateType} onPress={() => setPlateType(p)} />
              ))}
            </ScrollView>
            <PlateInput
              letters={plateLetters}
              numbers={plateNumbers}
              onChangeLetters={(v) => {
                setPlateLetters(sanitizePlateLetters(v));
                setPlateTouched(true);
              }}
              onChangeNumbers={(v) => {
                setPlateNumbers(sanitizePlateDigits(v));
                setPlateTouched(true);
              }}
              bandColor={PLATE_BAND_COLOR[plateType]}
              lettersLabel={t('plateLettersHintWord')}
              numbersLabel={t('plateNumbersHintWord')}
              error={!!plateError}
            />
            <FieldError message={plateError ? t(plateError) : null} />
            <Text style={{ color: colors.textSecondary, fontSize: 13, lineHeight: 18 }}>{t('plateSkipHint')}</Text>
          </View>
        ) : null}

        {currentPhoto ? (
          <View style={{ gap: 8 }}>
            <FieldLabel>{t('vehiclePhotoLabel')}</FieldLabel>
            <Card padding={0}>
              <Image source={{ uri: currentPhoto }} style={{ width: '100%', aspectRatio: 16 / 9, borderRadius: 22 }} contentFit="cover" />
            </Card>
            <PressScale
              haptic={false}
              accessibilityRole="button"
              onPress={() => (photo ? setPhoto(null) : setRemoveExistingPhoto(true))}
              style={{ flexDirection: 'row', alignItems: 'center', gap: 6, alignSelf: 'flex-start', paddingVertical: 6 }}
            >
              <Icon icon={Trash} size={18} color={colors.error} />
              <Text weight={600} style={{ color: colors.error, fontSize: 15 }}>
                {t('removePhoto')}
              </Text>
            </PressScale>
          </View>
        ) : null}
      </View>
    </Screen>
  );
}

function Row({ children }: { children: ReactNode }) {
  return (
    <View className="flex-row" style={{ gap: 12, alignItems: 'flex-start' }}>
      {Children.map(children, (c) => (
        <View style={{ flex: 1, minWidth: 0 }}>{c}</View>
      ))}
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

/** A round swatch with its name; the selected one gets a ring and a bold label. */
function ColorSwatch({ label, hex, selected, onPress }: { label: string; hex?: string | null; selected: boolean; onPress: () => void }) {
  const { colors } = useTheme();
  return (
    <PressScale
      onPress={onPress}
      accessibilityRole="radio"
      accessibilityState={{ selected }}
      accessibilityLabel={label}
      style={{ alignItems: 'center', width: 58, gap: 6 }}
    >
      <View style={{ width: 52, height: 52, borderRadius: 26, borderWidth: 2.5, borderColor: selected ? colors.textPrimary : 'transparent', alignItems: 'center', justifyContent: 'center' }}>
        <View style={{ width: 40, height: 40, borderRadius: 20, backgroundColor: hex ?? colors.cardHighlight, borderWidth: 1, borderColor: colors.border }} />
      </View>
      <Text weight={selected ? 700 : 400} numberOfLines={1} style={{ fontSize: 13, color: selected ? colors.textPrimary : colors.textSecondary }}>
        {label}
      </Text>
    </PressScale>
  );
}

/** Plate-type pill with the type's band colour; the selected one is filled. */
function PlateTypeChip({ label, band, selected, onPress }: { label: string; band: string; selected: boolean; onPress: () => void }) {
  const { colors, scheme } = useTheme();
  return (
    <PressScale
      onPress={onPress}
      accessibilityRole="radio"
      accessibilityState={{ selected }}
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: 8,
        minHeight: 40,
        paddingHorizontal: 16,
        borderRadius: 999,
        backgroundColor: selected ? colors.primary : colors.card,
        ...(selected ? null : raised(scheme, 'control')),
      }}
    >
      <View style={{ width: 18, height: 12, borderRadius: 3, backgroundColor: band, borderWidth: 1, borderColor: withAlpha('#000000', 0.15) }} />
      <Text weight={600} style={{ fontSize: 16, color: selected ? colors.onPrimary : colors.textPrimary }}>
        {label}
      </Text>
    </PressScale>
  );
}
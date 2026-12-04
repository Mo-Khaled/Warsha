/**
 * Add / edit vehicle. Port of add_edit_vehicle_screen.dart and
 * vehicle_form_cubit.dart. Editing can only change colour, transmission,
 * mileage, photo, and the plate if none was set (the backend locks the rest).
 */
import { useState } from 'react';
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
  BrandLogo,
  Card,
  ErrorView,
  FieldError,
  LoadingView,
  Screen,
  SectionHeader,
  SelectField,
  Text,
  toast,
} from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { localizeColor, localizeTransmission } from '@/lib/lookupLocalizations';
import { asBlob, pickPhoto, type PickedFile } from '@/lib/photo';
import { refresh } from '@/lib/refresh';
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

  return (
    <Screen title={isEdit ? t('editVehicle') : t('addVehicle')}>
      <ScrollView keyboardShouldPersistTaps="handled" contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 40 }}>
        {isEdit ? (
          <Card>
            <Text weight={700}>{vehicleDisplayName(editing)}</Text>
            <Text style={{ color: colors.textMuted, marginTop: 4 }}>
              {localizeDigits(editing.year ?? '')} · {t('immutableVehicleFieldsTooltip')}
            </Text>
          </Card>
        ) : (
          <>
            <SelectField
              label={t('brand')}
              value={brandId}
              searchable
              error={required(brandId)}
              options={(brands.data ?? []).map((b) => ({ value: b.id!, label: name(b), left: <BrandLogo brandName={b.name ?? ''} logoUrl={b.logoUrl} size={28} radius={6} /> }))}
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
            <SelectField
              label={t('year')}
              value={year}
              error={required(year)}
              options={modelYears().map((y) => ({ value: y, label: localizeDigits(y) }))}
              onChange={setYear}
            />
          </>
        )}

        <SelectField
          label={`${t('color')} (${t('optionalLabel')})`}
          value={colorId}
          searchable
          options={(lookupColors.data ?? []).map((c) => ({
            value: c.id!,
            label: localizeColor(c.name, c.nameAr),
            left: <View style={{ width: 20, height: 20, borderRadius: 10, backgroundColor: c.hexValue ?? colors.cardHighlight, borderWidth: 1, borderColor: colors.border }} />,
          }))}
          onChange={setColorId}
        />
        <SelectField
          label={t('transmissionType')}
          value={transmissionId}
          error={isEdit ? null : required(transmissionId)}
          options={(transmissions.data ?? []).map((x) => ({ value: x.id!, label: localizeTransmission(x.name) }))}
          onChange={setTransmissionId}
        />
        <View>
          <AppTextField
            label={t('mileage')}
            value={mileage}
            onChangeText={(v) => setMileage(formatMileageInput(v))}
            keyboardType="number-pad"
            suffix={<Text style={{ color: colors.textMuted }}>{t('km')}</Text>}
          />
          <FieldError message={submitted && mileageValue == null ? t('pleaseEnterCurrentMileage') : null} />
        </View>

        {canSetPlate ? (
          <>
            <SectionHeader label={`${t('licensePlateLabel')} (${t('optionalLabel')})`} />
            <SelectField
              label={t('plateTypeLabel')}
              value={plateType}
              options={PLATE_TYPES.map((p) => ({
                value: p,
                label: t(PLATE_TYPE_LABEL_KEY[p]),
                left: <View style={{ width: 20, height: 12, borderRadius: 2, backgroundColor: PLATE_BAND_COLOR[p] }} />,
              }))}
              onChange={setPlateType}
            />
            <View className="flex-row" style={{ gap: 12 }}>
              <View style={{ flex: 1 }}>
                <AppTextField
                  label={t('plateLettersHintWord')}
                  value={plateLetters}
                  onChangeText={(v) => {
                    setPlateLetters(sanitizePlateLetters(v));
                    setPlateTouched(true);
                  }}
                  autoCorrect={false}
                />
              </View>
              <View style={{ flex: 1 }}>
                <AppTextField
                  label={t('plateNumbersHintWord')}
                  value={plateNumbers}
                  onChangeText={(v) => {
                    setPlateNumbers(sanitizePlateDigits(v));
                    setPlateTouched(true);
                  }}
                  keyboardType="number-pad"
                />
              </View>
            </View>
            <FieldError message={plateError ? t(plateError) : null} />
            <Text style={{ color: colors.textMuted, fontSize: 12 }}>{t('plateSkipHint')}</Text>
          </>
        ) : null}

        <SectionHeader label={t('vehiclePhotoLabel')} />
        {currentPhoto ? <Image source={{ uri: currentPhoto }} style={{ width: '100%', aspectRatio: 16 / 9, borderRadius: 12 }} contentFit="cover" /> : null}
        <View className="flex-row" style={{ gap: 12 }}>
          <View style={{ flex: 1 }}>
            <AppButton outlined icon="photo-camera" text={currentPhoto ? t('changePhoto') : t('addPhoto')} onPress={() => void choosePhoto()} />
          </View>
          {currentPhoto ? (
            <View style={{ flex: 1 }}>
              <AppButton
                outlined
                icon="delete"
                text={t('removePhoto')}
                foregroundColor={colors.error}
                onPress={() => (photo ? setPhoto(null) : setRemoveExistingPhoto(true))}
              />
            </View>
          ) : null}
        </View>

        <View style={{ marginTop: 12 }}>
          <AppButton text={isEdit ? t('saveChanges') : t('saveVehicle')} loading={save.isPending} onPress={submit} />
        </View>
      </ScrollView>
    </Screen>
  );
}

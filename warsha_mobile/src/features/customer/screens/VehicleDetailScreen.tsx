/**
 * Vehicle detail: round back and share buttons, the brand over a large
 * model-and-year title with the Egyptian plate beside it, the photo if
 * there is one, a specs card (mileage, transmission, colour), and edit /
 * delete in the floating bottom bar. Logic is the port of
 * vehicle_detail_screen.dart.
 */
import { Share, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { Image } from 'expo-image';
import { deleteVehicleId, useGetVehicleId } from '@warsha/api';
import { AppButton, BottomActionBar, Card, ErrorView, LoadingView, PlateBadge, RoundButton, Screen, Text, toast } from '@/components/ui';
import { PencilSimple, ShareNetwork, Trash } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { displayName, localizeDigits } from '@/lib/locale';
import { localizeColor, localizeTransmission } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { PLATE_BAND_COLOR, splitPlateNumber, vehicleShareText, vehicleTitleWithYear } from '../logic/vehicles';
import { confirm } from './shared';

export function VehicleDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const vehicle = useGetVehicleId(id);
  const remove = useMutation({
    mutationFn: () => deleteVehicleId(id),
    onSuccess: () => {
      void refresh('vehicles');
      router.back();
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  if (vehicle.isPending) return <Screen title={t('vehicleDetailsTitle')}><LoadingView /></Screen>;
  if (vehicle.isError) return <Screen title={t('vehicleDetailsTitle')}><ErrorView error={vehicle.error} onRetry={() => void vehicle.refetch()} /></Screen>;
  const v = vehicle.data;
  const title = vehicleTitleWithYear(v);
  const brand = displayName(v.brandName, v.brandNameAr);
  const model = displayName(v.modelName, v.modelNameAr);
  const plate = splitPlateNumber(v.plateNumber);

  const share = () =>
    void Share.share({ message: vehicleShareText(t('shareVehicleIntro'), title, v.plateNumber ?? null) }).catch(() => undefined);
  const askDelete = () =>
    confirm({
      title: t('deleteVehicleTitle'),
      message: t('deleteVehiclePermanentWarning'),
      confirmText: t('delete'),
      cancelText: t('cancel'),
      destructive: true,
      onConfirm: () => remove.mutate(),
    });

  const specs = [
    { label: t('mileage'), value: v.mileage != null ? `${localizeDigits(v.mileage.toLocaleString('en-US'))} ${t('km')}` : null },
    { label: t('transmissionType'), value: localizeTransmission(v.transmissionTypeName) },
    { label: t('color'), value: localizeColor(v.colorName, v.colorNameAr) },
  ];

  return (
    <Screen
      scroll
      padding={20}
      actions={<RoundButton icon={ShareNetwork} onPress={share} accessibilityLabel={t('shareVehicleIntro')} />}
      footer={
        <BottomActionBar>
          <AppButton variant="neutral" icon={PencilSimple} text={t('editVehicle')} onPress={() => router.push({ pathname: '/customer/vehicles/[id]/edit', params: { id } })} />
          <AppButton variant="destructive" icon={Trash} text={t('delete')} loading={remove.isPending} onPress={askDelete} />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 20 }}>
        <View className="flex-row items-end" style={{ gap: 16 }}>
          <View style={{ flex: 1 }}>
            {brand ? (
              <Text style={{ color: colors.textSecondary, fontSize: 16 }} numberOfLines={1}>
                {brand}
              </Text>
            ) : null}
            <Text variant="largeTitle" style={{ marginTop: 2 }}>
              {[model || title, v.year ? localizeDigits(v.year) : null].filter(Boolean).join(' ')}
            </Text>
          </View>
          {plate.letters || plate.numbers ? (
            <View style={{ marginBottom: 6 }}>
              <PlateBadge letters={plate.letters} numbers={plate.numbers} bandColor={PLATE_BAND_COLOR.PRIVATE} scale={0.9} />
            </View>
          ) : null}
        </View>

        {v.imageUrl ? (
          <Card padding={0}>
            <Image source={{ uri: v.imageUrl }} style={{ width: '100%', aspectRatio: 16 / 9, borderRadius: 22 }} contentFit="cover" accessibilityLabel={title} />
          </Card>
        ) : null}

        <Card>
          <View className="flex-row" style={{ gap: 12 }}>
            {specs.map((s) => (
              <View key={s.label} style={{ flex: 1 }}>
                <Text style={{ color: colors.textSecondary, fontSize: 13 }} numberOfLines={1}>
                  {s.label}
                </Text>
                <Text variant="headline" numberOfLines={1} style={{ marginTop: 4 }}>
                  {s.value || '—'}
                </Text>
              </View>
            ))}
          </View>
        </Card>
      </View>
    </Screen>
  );
}

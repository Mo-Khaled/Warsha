/** Port of vehicle_detail_screen.dart: specs, share, edit, delete. */
import { ScrollView, Share, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { Image } from 'expo-image';
import { MaterialIcons } from '@expo/vector-icons';
import { deleteVehicleId, useGetVehicleId } from '@warsha/api';
import { AppButton, Card, ErrorView, InfoRow, LoadingView, PressScale, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { localizeColor, localizeTransmission } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { formatPlateNumber, vehicleShareText, vehicleTitleWithYear } from '../logic/vehicles';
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

  return (
    <Screen
      title={t('vehicleDetailsTitle')}
      actions={
        <PressScale onPress={share} accessibilityLabel={t('shareVehicleIntro')} style={{ padding: 12 }}>
          <MaterialIcons name="share" size={22} color={colors.textPrimary} />
        </PressScale>
      }
    >
      <ScrollView contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 32 }}>
        {v.imageUrl ? <Image source={{ uri: v.imageUrl }} style={{ width: '100%', aspectRatio: 16 / 9, borderRadius: 16 }} contentFit="cover" /> : null}
        <Text variant="titleLarge" weight={800}>
          {title}
        </Text>
        <Card>
          <InfoRow icon="badge" label={t('licensePlateLabel')} value={formatPlateNumber(v.plateNumber)} />
          <InfoRow icon="palette" label={t('color')} value={localizeColor(v.colorName, v.colorNameAr)} />
          <InfoRow icon="settings" label={t('transmissionType')} value={localizeTransmission(v.transmissionTypeName)} />
          <InfoRow icon="speed" label={t('mileage')} value={v.mileage != null ? `${localizeDigits(v.mileage.toLocaleString('en-US'))} ${t('km')}` : undefined} />
        </Card>
        <View style={{ gap: 12, marginTop: 8 }}>
          <AppButton icon="edit" text={t('editVehicle')} onPress={() => router.push({ pathname: '/customer/vehicles/[id]/edit', params: { id } })} />
          <AppButton outlined icon="delete" text={t('delete')} foregroundColor={colors.error} loading={remove.isPending} onPress={askDelete} />
        </View>
      </ScrollView>
    </Screen>
  );
}

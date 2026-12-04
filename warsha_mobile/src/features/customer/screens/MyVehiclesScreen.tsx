/** Port of my_vehicles_screen.dart: list, add, and choose the primary vehicle. */
import { useState } from 'react';
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useGetLookupBrands, useGetVehicle } from '@warsha/api';
import { AppButton, BrandLogo, Card, QueryList, Screen, Text } from '@/components/ui';
import { haptics } from '@/lib/haptics';
import { prefs, PrefKey } from '@/lib/storage';
import { useTheme } from '@/theme/ThemeProvider';
import { formatPlateNumber, vehicleTitleWithYear } from '../logic/vehicles';

export function MyVehiclesScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const vehicles = useGetVehicle();
  const brands = useGetLookupBrands({ query: { staleTime: 10 * 60_000 } });
  const [primaryId, setPrimaryId] = useState(() => prefs.get(PrefKey.primaryVehicleId));

  const setPrimary = (id: string) => {
    haptics.selection();
    prefs.set(PrefKey.primaryVehicleId, id);
    setPrimaryId(id);
  };
  const logoFor = (brandId?: string) => brands.data?.find((b) => b.id === brandId)?.logoUrl;
  const list = vehicles.data ?? [];
  const effectivePrimary = list.some((v) => v.id === primaryId) ? primaryId : list[0]?.id;

  return (
    <Screen showBack={false} title={t('myVehicles')}>
      <QueryList
        query={vehicles}
        data={list}
        keyExtractor={(v) => v.id!}
        empty={{ icon: 'directions-car', message: t('noVehiclesAddedYet'), actionLabel: t('addVehicle'), onAction: () => router.push('/customer/vehicles/add') }}
        header={
          list.length > 0 ? (
            <View style={{ marginBottom: 12 }}>
              <AppButton icon="add" text={t('addVehicle')} onPress={() => router.push('/customer/vehicles/add')} />
            </View>
          ) : null
        }
        renderItem={({ item: v }) => {
          const isPrimary = v.id === effectivePrimary;
          return (
            <Card onPress={() => router.push({ pathname: '/customer/vehicles/[id]', params: { id: v.id! } })}>
              <View className="flex-row items-center" style={{ gap: 12 }}>
                <BrandLogo brandName={v.brandName ?? ''} logoUrl={logoFor(v.brandId)} size={44} />
                <View style={{ flex: 1 }}>
                  <Text weight={700}>{vehicleTitleWithYear(v)}</Text>
                  {v.plateNumber ? <Text style={{ color: colors.textMuted, marginTop: 2 }}>{formatPlateNumber(v.plateNumber)}</Text> : null}
                </View>
                {isPrimary ? (
                  <Text weight={700} style={{ color: colors.primary, fontSize: 12 }}>
                    {t('primaryBadge')}
                  </Text>
                ) : (
                  <Text style={{ color: colors.textSecondary, fontSize: 12 }} onPress={() => setPrimary(v.id!)} accessibilityRole="button">
                    {t('setAsPrimary')}
                  </Text>
                )}
              </View>
            </Card>
          );
        }}
      />
    </Screen>
  );
}

/**
 * My vehicles: large title with a round add button, one photo card per car
 * (photo or brand logo, name and year, transmission / colour / mileage, the
 * Egyptian plate, primary chip or "set as primary"), then a dashed card to
 * add another. Logic unchanged from the port of my_vehicles_screen.dart.
 */
import { useState } from 'react';
import { View } from 'react-native';
import { Image } from 'expo-image';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useGetLookupBrands, useGetVehicle, type VehicleDto } from '@warsha/api';
import { Badge, BrandLogo, Card, Icon, LargeTitleHeader, PlateBadge, PressScale, QueryList, RoundButton, TAB_BAR_SPACE, Text } from '@/components/ui';
import { Car, Plus } from '@/components/ui/icons';
import { haptics } from '@/lib/haptics';
import { displayName, localizeDigits } from '@/lib/locale';
import { prefs, PrefKey } from '@/lib/storage';
import { useTheme } from '@/theme/ThemeProvider';
import { PLATE_BAND_COLOR, splitPlateNumber, vehicleTitleWithYear } from '../logic/vehicles';

export function MyVehiclesScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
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
  const add = () => router.push('/customer/vehicles/add');

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      <LargeTitleHeader title={t('myVehicles')} actions={<RoundButton icon={Plus} onPress={add} accessibilityLabel={t('addVehicle')} />} />
      <QueryList
        query={vehicles}
        data={list}
        keyExtractor={(v) => v.id!}
        contentPadding={20}
        bottomInset={TAB_BAR_SPACE + insets.bottom}
        empty={{ icon: Car, message: t('noVehiclesAddedYet'), actionLabel: t('addVehicle'), actionIcon: Plus, onAction: add }}
        footer={<AddVehicleCard onPress={add} />}
        renderItem={({ item: v }) => (
          <VehicleCard
            vehicle={v}
            logoUrl={logoFor(v.brandId)}
            isPrimary={v.id === effectivePrimary}
            onSetPrimary={() => setPrimary(v.id!)}
          />
        )}
      />
    </View>
  );
}

function VehicleCard({ vehicle: v, logoUrl, isPrimary, onSetPrimary }: { vehicle: VehicleDto; logoUrl?: string | null; isPrimary: boolean; onSetPrimary: () => void }) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const plate = splitPlateNumber(v.plateNumber);
  const color = i18n.language === 'ar' ? v.colorNameAr || v.colorName : v.colorName;
  const details = [
    v.transmissionTypeName,
    color,
    v.mileage != null ? `${localizeDigits(v.mileage.toLocaleString('en-US'))} ${t('km')}` : null,
  ].filter(Boolean);

  return (
    <Card padding={0} onPress={() => router.push({ pathname: '/customer/vehicles/[id]', params: { id: v.id! } })} accessibilityLabel={vehicleTitleWithYear(v)}>
      {v.imageUrl ? (
        <Image source={{ uri: v.imageUrl }} style={{ width: '100%', aspectRatio: 2, borderTopLeftRadius: 22, borderTopRightRadius: 22 }} contentFit="cover" />
      ) : (
        <View style={{ height: 96, borderTopLeftRadius: 22, borderTopRightRadius: 22, backgroundColor: colors.cardHighlight, alignItems: 'center', justifyContent: 'center' }}>
          {logoUrl ? (
            <BrandLogo brandName={displayName(v.brandName, v.brandNameAr)} logoUrl={logoUrl} size={52} radius={14} />
          ) : (
            <Icon icon={Car} size={40} color={colors.textTertiary} />
          )}
        </View>
      )}
      <View className="flex-row items-center" style={{ gap: 12, padding: 16 }}>
        <View style={{ flex: 1 }}>
          <View className="flex-row items-center flex-wrap" style={{ gap: 8 }}>
            <Text weight={700} style={{ fontSize: 18, flexShrink: 1 }}>
              {vehicleTitleWithYear(v)}
            </Text>
            {isPrimary ? <Badge label={t('primaryBadge')} tone="filled" size="small" /> : null}
          </View>
          {details.length > 0 ? (
            <Text style={{ color: colors.textSecondary, fontSize: 14, marginTop: 2 }} numberOfLines={1}>
              {/* Each item in its own isolate so Latin API names keep the list in Arabic (RTL) order. */}
              {i18n.language === 'ar' ? `\u200F${details.map((d) => `\u2068${d}\u2069`).join('، ')}` : details.join(', ')}
            </Text>
          ) : null}
          {!isPrimary ? (
            <PressScale haptic={false} accessibilityRole="button" onPress={onSetPrimary} style={{ alignSelf: 'flex-start', paddingTop: 8 }}>
              <Text weight={600} style={{ fontSize: 14, textDecorationLine: 'underline' }}>
                {t('setAsPrimary')}
              </Text>
            </PressScale>
          ) : null}
        </View>
        {plate.letters || plate.numbers ? <PlateBadge letters={plate.letters} numbers={plate.numbers} bandColor={PLATE_BAND_COLOR.PRIVATE} scale={0.72} /> : null}
      </View>
    </Card>
  );
}

function AddVehicleCard({ onPress }: { onPress: () => void }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <PressScale profile="card" onPress={onPress} accessibilityRole="button" accessibilityLabel={t('addVehicle')}>
      <View
        className="flex-row items-center"
        style={{ gap: 14, padding: 16, borderRadius: 22, borderWidth: 1.5, borderStyle: 'dashed', borderColor: colors.textTertiary }}
      >
        <View style={{ width: 44, height: 44, borderRadius: 14, backgroundColor: colors.cardHighlight, alignItems: 'center', justifyContent: 'center' }}>
          <Icon icon={Plus} size={22} color={colors.textPrimary} weight="bold" />
        </View>
        <Text weight={600} style={{ fontSize: 17 }}>
          {t('addVehicle')}
        </Text>
      </View>
    </PressScale>
  );
}

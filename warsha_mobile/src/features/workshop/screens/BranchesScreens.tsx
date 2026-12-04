/**
 * Port of manage_branches_screen.dart. The workshop's own address is shown
 * first as the main branch (edited on the workshop form); extra branches can
 * be added, edited and deleted. The bottom-sheet form became its own screen.
 */
import { useState } from 'react';
import { RefreshControl, ScrollView, Switch, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import { deleteWorkshopIdBranchesBranchId, postWorkshopIdBranches, putWorkshopIdBranchesBranchId, type WorkshopBranchDto } from '@warsha/api';
import { AppButton, AppTextField, Card, DuotoneIconBadge, ErrorView, LoadingView, PressScale, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { captureLocation, reverseGeocode } from '@/lib/location';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { confirm } from '@/features/customer/screens/shared';
import type { LatLng } from '@/features/customer/logic/workshops';
import { useMyWorkshop } from '../api';
import { branchAddress, mainBranchOf, optional } from '../logic';

export function ManageBranchesScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const workshop = useMyWorkshop();
  const remove = useMutation({
    mutationFn: (branchId: string) => deleteWorkshopIdBranchesBranchId(workshop.data!.id!, branchId),
    onSuccess: () => void refresh('workshop'),
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  if (workshop.isPending) return <Screen title={t('branchesTitle')}><LoadingView /></Screen>;
  if (workshop.isError || !workshop.data) {
    return (
      <Screen title={t('branchesTitle')}>
        <ErrorView error={workshop.error} message={workshop.error ? undefined : t('noWorkshopYet')} onRetry={() => void workshop.refetch()} />
      </Screen>
    );
  }
  const w = workshop.data;
  const branches = [mainBranchOf(w), ...(w.branches ?? [])];

  return (
    <Screen title={t('branchesTitle')}>
      <ScrollView
        contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 24 }}
        refreshControl={<RefreshControl refreshing={workshop.isRefetching} onRefresh={() => void workshop.refetch()} tintColor={colors.primary} />}
      >
        {branches.map((b, i) => (
          <BranchCard
            key={b.id}
            branch={b}
            isMain={i === 0}
            onEdit={() => (i === 0 ? router.push('/workshop/setup') : router.push({ pathname: '/workshop/branches/edit', params: { id: b.id! } }))}
            onDelete={
              i === 0
                ? undefined
                : () =>
                    confirm({
                      title: t('deleteBranch'),
                      message: t('deleteBranchConfirm', { name: b.name }),
                      confirmText: t('delete'),
                      cancelText: t('cancel'),
                      destructive: true,
                      onConfirm: () => remove.mutate(b.id!),
                    })
            }
          />
        ))}
        <AppButton icon="add" text={t('addBranch')} onPress={() => router.push('/workshop/branches/edit')} />
      </ScrollView>
    </Screen>
  );
}

function BranchCard({ branch, isMain, onEdit, onDelete }: { branch: WorkshopBranchDto; isMain: boolean; onEdit: () => void; onDelete?: () => void }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Card>
      <View className="flex-row items-center" style={{ gap: 12 }}>
        <DuotoneIconBadge icon={isMain ? 'storefront' : 'location-on'} color={isMain ? colors.secondary : colors.glowBlue} size={40} />
        <View style={{ flex: 1, gap: 2 }}>
          <View className="flex-row items-center" style={{ gap: 6, flexWrap: 'wrap' }}>
            <Text weight={700}>{branch.name}</Text>
            {isMain ? <Text style={{ color: colors.amber, fontSize: 11 }}>★ {t('primaryBranch')}</Text> : null}
            {!branch.isActive ? <Text style={{ color: colors.error, fontSize: 11 }}>{t('inactiveLabel')}</Text> : null}
          </View>
          <Text style={{ color: colors.textMuted, fontSize: 13 }}>{branchAddress(branch) ?? t('noAddressSet')}</Text>
          {branch.phoneNumber ? <Text style={{ color: colors.textTertiary, fontSize: 12 }}>{branch.phoneNumber}</Text> : null}
        </View>
        <PressScale onPress={onEdit} accessibilityLabel={t('editLabel')} style={{ padding: 8 }}>
          <MaterialIcons name="edit" size={18} color={colors.textMuted} />
        </PressScale>
        {onDelete ? (
          <PressScale onPress={onDelete} accessibilityLabel={t('deleteBranch')} style={{ padding: 8 }}>
            <MaterialIcons name="delete-outline" size={18} color={colors.error} />
          </PressScale>
        ) : null}
      </View>
    </Card>
  );
}

/** Add (no id) or edit (id) a branch. */
export function BranchFormScreen() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  const { t } = useTranslation();
  const workshop = useMyWorkshop();
  const title = id ? t('editBranch') : t('addBranch');
  if (workshop.isPending) return <Screen title={title}><LoadingView /></Screen>;
  if (workshop.isError || !workshop.data) return <Screen title={title}><ErrorView error={workshop.error} onRetry={() => void workshop.refetch()} /></Screen>;
  const branch = id ? workshop.data.branches?.find((b) => b.id === id) : undefined;
  if (id && !branch) return <Screen title={title}><ErrorView message={t('unexpectedError')} /></Screen>;
  return <BranchForm key={id ?? 'new'} workshopId={workshop.data.id!} branch={branch} />;
}

function BranchForm({ workshopId, branch }: { workshopId: string; branch?: WorkshopBranchDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [fields, setFields] = useState({
    name: branch?.name ?? '',
    city: branch?.city ?? '',
    street: branch?.street ?? '',
    landmark: branch?.landmark ?? '',
    mapsUrl: branch?.mapsUrl ?? '',
    phone: branch?.phoneNumber ?? '',
  });
  const [isActive, setIsActive] = useState(branch?.isActive ?? true);
  const [position, setPosition] = useState<LatLng | null>(branch?.latitude != null && branch.longitude != null ? { latitude: branch.latitude, longitude: branch.longitude } : null);
  const [address, setAddress] = useState<string | null>(null);
  const [locationError, setLocationError] = useState<string>();
  const [submitted, setSubmitted] = useState(false);
  const set = (k: keyof typeof fields) => (v: string) => setFields((f) => ({ ...f, [k]: v }));
  const required = (v: string) => (submitted && !v.trim() ? t('required') : undefined);

  const locate = useMutation({
    mutationFn: async () => {
      const p = await captureLocation();
      if (!p) throw new Error('location');
      return { p, a: await reverseGeocode(p) };
    },
    onMutate: () => setLocationError(undefined),
    onSuccess: ({ p, a }) => {
      setPosition(p);
      setAddress(a);
    },
    onError: () => setLocationError(t('locationDetectFailed')),
  });

  const save = useMutation({
    mutationFn: () => {
      const body = {
        name: fields.name.trim(),
        city: optional(fields.city),
        street: optional(fields.street),
        landmark: optional(fields.landmark),
        mapsUrl: optional(fields.mapsUrl),
        latitude: position?.latitude ?? null,
        longitude: position?.longitude ?? null,
        phoneNumber: fields.phone.trim(),
      };
      return branch ? putWorkshopIdBranchesBranchId(workshopId, branch.id!, { ...body, isActive }) : postWorkshopIdBranches(workshopId, body);
    },
    onSuccess: () => {
      void refresh('workshop');
      router.back();
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const submit = () => {
    setSubmitted(true);
    if (!fields.name.trim() || !fields.phone.trim()) return;
    save.mutate();
  };

  const locationLabel = position ? (address ?? `${position.latitude.toFixed(5)}, ${position.longitude.toFixed(5)}`) : t('useMyLocation');

  return (
    <Screen title={branch ? t('editBranch') : t('addBranch')} scroll padding={16}>
      <View style={{ gap: 16 }}>
        <AppTextField label={t('branchName')} value={fields.name} onChangeText={set('name')} error={required(fields.name)} />
        <AppTextField label={t('cityLabel')} value={fields.city} onChangeText={set('city')} />
        <AppTextField label={t('streetLabel')} value={fields.street} onChangeText={set('street')} />
        <AppTextField label={t('landmarkOptional')} value={fields.landmark} onChangeText={set('landmark')} />
        <AppTextField label={t('mapsLinkOptional')} value={fields.mapsUrl} onChangeText={set('mapsUrl')} keyboardType="url" autoCapitalize="none" autoCorrect={false} />
        <AppTextField label={t('phone')} value={fields.phone} onChangeText={set('phone')} keyboardType="phone-pad" error={required(fields.phone)} />
        <View style={{ gap: 4 }}>
          <AppButton outlined icon="my-location" loading={locate.isPending} text={locationLabel} onPress={() => locate.mutate()} />
          {locationError ? <Text style={{ color: colors.error, fontSize: 12 }}>{locationError}</Text> : null}
        </View>
        {branch ? (
          // The update endpoint takes isActive; Flutter never exposed it.
          <View className="flex-row items-center" style={{ gap: 12 }}>
            <Text style={{ flex: 1 }}>{t('branchActive')}</Text>
            <Switch value={isActive} onValueChange={setIsActive} accessibilityLabel={t('branchActive')} />
          </View>
        ) : null}
        <AppButton text={t('saveBranch')} loading={save.isPending} onPress={submit} />
      </View>
    </Screen>
  );
}

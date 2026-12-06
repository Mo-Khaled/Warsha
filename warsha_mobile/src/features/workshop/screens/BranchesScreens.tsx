/**
 * Branches: the workshop's own address first as the primary branch (edited
 * on the workshop form), then the extra branches as cards (tile, name,
 * badges, address, phone; tap to edit, trash to delete), and a dashed "add
 * branch" card. The form keeps save in the bottom bar. Logic is the port of
 * manage_branches_screen.dart.
 */
import { useState } from 'react';
import { RefreshControl, ScrollView, Switch, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { deleteWorkshopIdBranchesBranchId, postWorkshopIdBranches, putWorkshopIdBranchesBranchId, type WorkshopBranchDto } from '@warsha/api';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { AppButton, AppTextField, Badge, BottomActionBar, Card, ErrorView, FieldError, Icon, IconTile, ListGroup, ListRow, LoadingView, PressScale, Screen, Text, toast } from '@/components/ui';
import { CaretRight, MapPin, NavigationArrow, Plus, Storefront, Trash } from '@/components/ui/icons';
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
  const insets = useSafeAreaInsets();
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
        contentContainerStyle={{ padding: 20, gap: 12, paddingBottom: insets.bottom + 24 }}
        refreshControl={<RefreshControl refreshing={workshop.isRefetching} onRefresh={() => void workshop.refetch()} tintColor={colors.textSecondary} />}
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
        <PressScale profile="card" onPress={() => router.push('/workshop/branches/edit')} accessibilityRole="button" accessibilityLabel={t('addBranch')}>
          <View
            className="flex-row items-center"
            style={{ gap: 14, padding: 16, borderRadius: 22, borderWidth: 1.5, borderStyle: 'dashed', borderColor: colors.textTertiary }}
          >
            <IconTile icon={Plus} size={44} />
            <Text weight={600} style={{ fontSize: 17 }}>
              {t('addBranch')}
            </Text>
          </View>
        </PressScale>
      </ScrollView>
    </Screen>
  );
}

function BranchCard({ branch, isMain, onEdit, onDelete }: { branch: WorkshopBranchDto; isMain: boolean; onEdit: () => void; onDelete?: () => void }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Card onPress={onEdit} accessibilityLabel={branch.name ?? undefined}>
      <View className="flex-row items-center" style={{ gap: 12 }}>
        <IconTile icon={isMain ? Storefront : MapPin} color={isMain ? colors.accent : undefined} />
        <View style={{ flex: 1, gap: 3 }}>
          <View className="flex-row items-center" style={{ gap: 8, flexWrap: 'wrap' }}>
            <Text weight={700} style={{ fontSize: 16, flexShrink: 1 }}>
              {branch.name}
            </Text>
            {isMain ? <Badge label={t('primaryBranch')} tone="filled" size="small" /> : null}
            {!isMain && branch.isActive === false ? <Badge label={t('inactiveLabel')} tone="muted" size="small" /> : null}
          </View>
          <Text style={{ color: colors.textSecondary, fontSize: 14 }} numberOfLines={2}>
            {branchAddress(branch) ?? t('noAddressSet')}
          </Text>
          {branch.phoneNumber ? <Text style={{ color: colors.textTertiary, fontSize: 13 }}>{`\u2066${branch.phoneNumber}\u2069`}</Text> : null}
        </View>
        {onDelete ? (
          <PressScale haptic={false} onPress={onDelete} accessibilityRole="button" accessibilityLabel={t('deleteBranch')} hitSlop={8} style={{ padding: 6 }}>
            <Icon icon={Trash} size={20} color={colors.error} />
          </PressScale>
        ) : null}
        <Icon icon={CaretRight} size={18} color={colors.textTertiary} directional />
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
    <Screen
      title={branch ? t('editBranch') : t('addBranch')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={t('saveBranch')} loading={save.isPending} onPress={submit} />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 16 }}>
        <AppTextField label={t('branchName')} value={fields.name} onChangeText={set('name')} error={required(fields.name)} />
        <AppTextField label={t('phone')} value={fields.phone} onChangeText={set('phone')} keyboardType="phone-pad" error={required(fields.phone)} />
        <AppTextField label={t('cityLabel')} value={fields.city} onChangeText={set('city')} />
        <AppTextField label={t('streetLabel')} value={fields.street} onChangeText={set('street')} />
        <AppTextField label={t('landmarkOptional')} value={fields.landmark} onChangeText={set('landmark')} />
        <AppTextField label={t('mapsLinkOptional')} value={fields.mapsUrl} onChangeText={set('mapsUrl')} keyboardType="url" autoCapitalize="none" autoCorrect={false} />
        <View style={{ gap: 6 }}>
          <AppButton variant="outline" icon={NavigationArrow} loading={locate.isPending} text={locationLabel} onPress={() => locate.mutate()} />
          <FieldError message={locationError} />
        </View>
        {branch ? (
          // The update endpoint takes isActive; Flutter never exposed it.
          <ListGroup>
            <ListRow
              icon={Storefront}
              title={t('branchActive')}
              right={
                <Switch
                  value={isActive}
                  onValueChange={setIsActive}
                  trackColor={{ true: colors.accent, false: colors.cardHighlightStrong }}
                  accessibilityLabel={t('branchActive')}
                />
              }
            />
          </ListGroup>
        ) : null}
      </View>
    </Screen>
  );
}

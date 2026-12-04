/**
 * Ports of profile_screen.dart, edit_profile_screen.dart,
 * change_password_screen.dart and delete_account_screen.dart.
 */
import { useState } from 'react';
import { Alert, RefreshControl, ScrollView, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import type { TFunction } from 'i18next';
import { deleteUserAccount, postAuthChangePassword, postUserProfilePhoto, putUserProfile, useGetUserMe } from '@warsha/api';
import { AppButton, AppTextField, Card, ErrorView, InfoRow, ListRow, LoadingView, PressScale, Screen, Text, toast, UserAvatar } from '@/components/ui';
import { PasswordField } from '@/features/auth/components/PasswordField';
import { PasswordStrength } from '@/features/auth/components/PasswordStrength';
import { validatePassword } from '@/features/auth/password';
import { errorMessage } from '@/lib/errors';
import { displayName } from '@/lib/locale';
import { asBlob, pickPhoto } from '@/lib/photo';
import { refresh } from '@/lib/refresh';
import { useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { GoProBanner } from '@/features/subscription/SubscriptionScreens';
import { PreferencesCard } from '../components/PreferencesCard';

export function confirmSignOut(t: TFunction) {
  Alert.alert(t('signOutTitle'), t('signOutConfirm'), [
    { text: t('cancel'), style: 'cancel' },
    { text: t('signOut'), style: 'destructive', onPress: () => void useAuthStore.getState().logout() },
  ]);
}

/** Keeps the session's cached user in step with the server copy. */
function useSyncedMe() {
  const me = useGetUserMe();
  const setUser = useAuthStore((s) => s.setUser);
  return { me, sync: (u: Parameters<typeof setUser>[0]) => void setUser(u).then(() => refresh('profile')) };
}

export function ProfileScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const { me } = useSyncedMe();

  if (me.isPending) return <Screen title={t('profile')}><LoadingView /></Screen>;
  if (me.isError) return <Screen title={t('profile')}><ErrorView error={me.error} onRetry={() => void me.refetch()} /></Screen>;
  const u = me.data;
  const name = displayName(u.fullName, u.nameAr);

  return (
    <Screen title={t('profile')}>
      <ScrollView
        contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 40 }}
        refreshControl={<RefreshControl refreshing={me.isRefetching} onRefresh={() => void me.refetch()} tintColor={colors.primary} />}
      >
        <View className="items-center" style={{ gap: 8, paddingVertical: 8 }}>
          <UserAvatar photoUrl={u.profileImage} name={name} size={88} />
          <Text variant="titleLarge" weight={800}>
            {name}
          </Text>
          <Text style={{ color: colors.textMuted }}>{u.email}</Text>
        </View>
        <Card>
          <InfoRow icon="mail-outline" label={t('email')} value={u.email ?? undefined} />
          <InfoRow icon="phone" label={t('phone')} value={u.phone ?? undefined} />
        </Card>
        <Card>
          <ListRow icon="edit" title={t('editProfile')} onPress={() => router.push('/account/edit-profile')} />
          <ListRow icon="lock-outline" title={t('changePassword')} onPress={() => router.push('/account/change-password')} />
          <ListRow icon="notifications-none" title={t('notifications')} onPress={() => router.push('/customer/notifications')} />
        </Card>
        <GoProBanner />
        <Card>
          <ListRow icon="workspace-premium" title={t('mySubscription')} onPress={() => router.push('/subscription/my')} />
        </Card>
        <PreferencesCard />
        <Card>
          <ListRow icon="logout" title={t('signOut')} danger onPress={() => confirmSignOut(t)} />
          <ListRow icon="delete-forever" title={t('deleteAccount')} danger onPress={() => router.push('/account/delete-account')} />
        </Card>
      </ScrollView>
    </Screen>
  );
}

export function EditProfileScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const { me, sync } = useSyncedMe();
  const [fullName, setFullName] = useState<string | null>(null);
  const [nameAr, setNameAr] = useState<string | null>(null);
  const [nameError, setNameError] = useState<string>();

  const save = useMutation({
    mutationFn: () => putUserProfile({ fullName: (fullName ?? me.data?.fullName ?? '').trim(), nameAr: (nameAr ?? me.data?.nameAr ?? '').trim() }),
    onSuccess: (u) => {
      sync(u);
      toast.success(t('profileUpdatedSuccessfully'));
      router.back();
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });
  const photo = useMutation({
    mutationFn: async () => {
      const file = await pickPhoto(t('profilePhotoLabel'));
      return file ? postUserProfilePhoto({ File: asBlob(file) }) : null;
    },
    onSuccess: (u) => u && sync(u),
    onError: (e) => toast.error(e instanceof Error && e.message === 'CAMERA_PERMISSION_DENIED' ? t('vehiclePhotoPickFailed') : errorMessage(e, t)),
  });

  if (me.isPending) return <Screen title={t('editProfile')}><LoadingView /></Screen>;
  if (me.isError) return <Screen title={t('editProfile')}><ErrorView error={me.error} onRetry={() => void me.refetch()} /></Screen>;
  const u = me.data;
  const nameValue = fullName ?? u.fullName ?? '';

  const submit = () => {
    if (!nameValue.trim()) return setNameError(t('nameRequired'));
    save.mutate();
  };

  return (
    <Screen title={t('editProfile')} scroll padding={16}>
      <View style={{ gap: 16 }}>
        <PressScale onPress={() => photo.mutate()} accessibilityLabel={t('profilePhotoLabel')} style={{ alignSelf: 'center', alignItems: 'center', gap: 6 }}>
          <UserAvatar photoUrl={u.profileImage} name={displayName(u.fullName, u.nameAr)} size={88} />
          <Text style={{ color: colors.primary }}>{photo.isPending ? t('loading') : t('changePhoto')}</Text>
        </PressScale>
        <AppTextField
          label={t('fullName')}
          value={nameValue}
          onChangeText={(v) => {
            setFullName(v);
            setNameError(undefined);
          }}
          error={nameError}
        />
        <AppTextField label={t('fullNameArabic')} placeholder={t('fullNameArabicHint')} value={nameAr ?? u.nameAr ?? ''} onChangeText={setNameAr} />
        <AppTextField label={t('email')} value={u.email ?? ''} editable={false} />
        <Text style={{ color: colors.textMuted, fontSize: 12, marginTop: -8 }}>{t('emailCannotBeChanged')}</Text>
        {u.phone ? (
          <>
            <AppTextField label={t('phone')} value={u.phone} editable={false} />
            <Text style={{ color: colors.textMuted, fontSize: 12, marginTop: -8 }}>{t('phoneCannotBeChanged')}</Text>
          </>
        ) : null}
        <AppButton text={t('saveChanges')} loading={save.isPending} onPress={submit} />
      </View>
    </Screen>
  );
}

export function ChangePasswordScreen() {
  const { t } = useTranslation();
  const [form, setForm] = useState({ current: '', next: '', confirm: '' });
  const [errors, setErrors] = useState<Partial<Record<keyof typeof form, string>>>({});
  const [focused, setFocused] = useState(false);
  const set = (k: keyof typeof form) => (v: string) => {
    setForm((f) => ({ ...f, [k]: v }));
    setErrors((e) => ({ ...e, [k]: undefined }));
  };

  const save = useMutation({
    mutationFn: () => postAuthChangePassword({ currentPassword: form.current, newPassword: form.next.trim() }),
    onSuccess: () => {
      toast.success(t('passwordUpdated'));
      router.back();
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const submit = () => {
    const e: typeof errors = {};
    if (!form.current) e.current = t('required');
    const rule = validatePassword(form.next, t);
    if (rule) e.next = rule;
    else if (form.next === form.current) e.next = t('newPasswordMustDiffer');
    if (!form.confirm) e.confirm = t('required');
    else if (form.confirm.trim() !== form.next.trim()) e.confirm = t('passwordsDoNotMatch');
    setErrors(e);
    if (Object.values(e).some(Boolean)) return;
    save.mutate();
  };

  return (
    <Screen title={t('changePassword')} scroll padding={16}>
      <View style={{ gap: 16 }}>
        <Text>{t('keepAccountSecure')}</Text>
        <PasswordField label={t('currentPassword')} value={form.current} onChangeText={set('current')} error={errors.current} autoComplete="current-password" textContentType="password" />
        <View>
          <PasswordField
            label={t('newPassword')}
            value={form.next}
            onChangeText={set('next')}
            error={errors.next}
            autoComplete="new-password"
            textContentType="newPassword"
            onFocus={() => setFocused(true)}
            onBlur={() => setFocused(false)}
          />
          <PasswordStrength password={form.next} visible={focused} />
        </View>
        <PasswordField label={t('confirmPassword')} value={form.confirm} onChangeText={set('confirm')} error={errors.confirm} autoComplete="new-password" textContentType="newPassword" />
        <AppButton text={t('updatePassword')} loading={save.isPending} onPress={submit} />
      </View>
    </Screen>
  );
}

export function DeleteAccountScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const remove = useMutation({
    mutationFn: () => deleteUserAccount(),
    onSuccess: () => void useAuthStore.getState().logout(),
    onError: (e) => toast.error(errorMessage(e, t)),
  });
  const ask = () =>
    Alert.alert(t('confirmAccountClosure'), t('accountClosureNotice'), [
      { text: t('cancel'), style: 'cancel' },
      { text: t('confirmAccountClosure'), style: 'destructive', onPress: () => remove.mutate() },
    ]);

  return (
    <Screen title={t('deleteAccount')} scroll padding={24}>
      <View style={{ gap: 16 }}>
        <Text>{t('deleteAccountConfirm')}</Text>
        <Text style={{ color: colors.textMuted }}>{t('deleteAccountReviewNotice')}</Text>
        <AppButton text={t('deleteAccount')} backgroundColor={colors.error} loading={remove.isPending} onPress={ask} />
      </View>
    </Screen>
  );
}

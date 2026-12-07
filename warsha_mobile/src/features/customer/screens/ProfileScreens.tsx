/**
 * Profile, edit profile, change password and delete account, restyled
 * (redesign 27-profile). Ports of profile_screen.dart, edit_profile_screen.dart,
 * change_password_screen.dart and delete_account_screen.dart.
 */
import { useState } from 'react';
import { RefreshControl, ScrollView, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import type { TFunction } from 'i18next';
import { deleteUserAccount, postAuthChangePassword, postUserProfilePhoto, putUserProfile, useGetSubscriptionMy, useGetUserMe, type UserDto } from '@warsha/api';
import { AppButton, AppTextField, BottomActionBar, ErrorView, Icon, IconTile, InfoRow, ListGroup, ListRow, LoadingView, PressScale, Screen, Text, toast, UserAvatar } from '@/components/ui';
import { confirm } from './shared';
import { Camera, Crown, Lock, PencilSimple, Trash, Warning } from '@/components/ui/icons';
import { PasswordField } from '@/features/auth/components/PasswordField';
import { PasswordStrength } from '@/features/auth/components/PasswordStrength';
import { validatePassword } from '@/features/auth/password';
import { errorMessage } from '@/lib/errors';
import { displayName } from '@/lib/locale';
import { asBlob, pickPhoto } from '@/lib/photo';
import { refresh } from '@/lib/refresh';
import { useAuthStore } from '@/stores/auth';
import { hasActiveSubscription } from '@/features/subscription/logic';
import { useTheme } from '@/theme/ThemeProvider';

export function confirmSignOut(t: TFunction) {
  confirm({
    title: t('signOutTitle'),
    message: t('signOutConfirm'),
    confirmText: t('signOut'),
    cancelText: t('cancel'),
    destructive: true,
    onConfirm: () => void useAuthStore.getState().logout(),
  });
}

/** Keeps the session's cached user in step with the server copy. */
function useSyncedMe() {
  const me = useGetUserMe();
  const setUser = useAuthStore((s) => s.setUser);
  return { me, sync: (u: Parameters<typeof setUser>[0]) => void setUser(u).then(() => refresh('profile')) };
}

/** Picks a photo and uploads it as the profile picture (profile and edit screens). */
function usePhotoUpload(sync: (u: UserDto) => void) {
  const { t } = useTranslation();
  return useMutation({
    mutationFn: async () => {
      const file = await pickPhoto(t('profilePhotoLabel'));
      return file ? postUserProfilePhoto({ File: asBlob(file) }) : null;
    },
    onSuccess: (u) => u && sync(u),
    onError: (e) => toast.error(e instanceof Error && e.message === 'CAMERA_PERMISSION_DENIED' ? t('vehiclePhotoPickFailed') : errorMessage(e, t)),
  });
}

/** Round avatar with a small camera badge; tapping changes the photo. */
function AvatarPicker({ photoUrl, name, busy, onPress }: { photoUrl?: string | null; name: string; busy: boolean; onPress: () => void }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <PressScale onPress={onPress} disabled={busy} accessibilityRole="button" accessibilityLabel={t('changePhoto')} style={{ alignSelf: 'center', opacity: busy ? 0.6 : 1 }}>
      <UserAvatar photoUrl={photoUrl} name={name} size={96} />
      <View
        style={{
          position: 'absolute',
          bottom: 0,
          end: 0,
          width: 32,
          height: 32,
          borderRadius: 16,
          backgroundColor: colors.primary,
          borderWidth: 3,
          borderColor: colors.background,
          alignItems: 'center',
          justifyContent: 'center',
        }}
      >
        <Icon icon={Camera} size={15} color={colors.onPrimary} weight="fill" />
      </View>
    </PressScale>
  );
}

/**
 * Profile: avatar (tap to change the photo), the name in the app's language
 * with the other spelling under it, email and phone, then edit, password,
 * subscription and delete account.
 */
export function ProfileScreen() {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const { me, sync } = useSyncedMe();
  const photo = usePhotoUpload(sync);

  const subscription = useGetSubscriptionMy();
  const subscribed = subscription.isSuccess && hasActiveSubscription(subscription.data);
  if (me.isPending) return <Screen title={t('profile')}><LoadingView /></Screen>;
  if (me.isError) return <Screen title={t('profile')}><ErrorView error={me.error} onRetry={() => void me.refetch()} /></Screen>;
  const u = me.data;
  const name = displayName(u.fullName, u.nameAr);
  const otherName = i18n.language === 'ar' ? (u.nameAr ? u.fullName : null) : u.nameAr;

  return (
    <Screen title={t('profile')}>
      <ScrollView
        contentContainerStyle={{ padding: 20, gap: 16, paddingBottom: 40 }}
        refreshControl={<RefreshControl refreshing={me.isRefetching} onRefresh={() => void me.refetch()} tintColor={colors.textSecondary} />}
      >
        <View style={{ alignItems: 'center', gap: 2, paddingBottom: 8 }}>
          <AvatarPicker photoUrl={u.profileImage} name={name} busy={photo.isPending} onPress={() => photo.mutate()} />
          <Text variant="title2" weight={700} style={{ marginTop: 12, textAlign: 'center' }}>
            {name}
          </Text>
          {otherName ? <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{otherName}</Text> : null}
        </View>
        <ListGroup>
          <InfoRow label={t('email')} value={u.email ? `\u2066${u.email}\u2069` : undefined} />
          <InfoRow label={t('phone')} value={u.phone ? `\u2066${u.phone}\u2069` : undefined} />
        </ListGroup>
        <ListGroup>
          <ListRow icon={PencilSimple} title={t('editProfile')} onPress={() => router.push('/account/edit-profile')} />
          <ListRow icon={Lock} title={t('changePassword')} onPress={() => router.push('/account/change-password')} />
          {subscribed ? <ListRow icon={Crown} title={t('mySubscription')} onPress={() => router.push('/subscription/my')} /> : null}
          <ListRow icon={Trash} title={t('deleteAccount')} danger onPress={() => router.push('/account/delete-account')} />
        </ListGroup>
      </ScrollView>
    </Screen>
  );
}

export function EditProfileScreen() {
  const { t } = useTranslation();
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
  const photo = usePhotoUpload(sync);

  if (me.isPending) return <Screen title={t('editProfile')}><LoadingView /></Screen>;
  if (me.isError) return <Screen title={t('editProfile')}><ErrorView error={me.error} onRetry={() => void me.refetch()} /></Screen>;
  const u = me.data;
  const nameValue = fullName ?? u.fullName ?? '';

  const submit = () => {
    if (!nameValue.trim()) return setNameError(t('nameRequired'));
    save.mutate();
  };

  return (
    <Screen
      title={t('editProfile')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={t('saveChanges')} loading={save.isPending} onPress={submit} />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 16 }}>
        <AvatarPicker photoUrl={u.profileImage} name={displayName(u.fullName, u.nameAr)} busy={photo.isPending} onPress={() => photo.mutate()} />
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
        <AppTextField label={t('email')} value={u.email ?? ''} editable={false} hint={t('emailCannotBeChanged')} />
        {u.phone ? <AppTextField label={t('phone')} value={u.phone} editable={false} hint={t('phoneCannotBeChanged')} /> : null}
      </View>
    </Screen>
  );
}

export function ChangePasswordScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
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
    <Screen
      title={t('changePassword')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={t('updatePassword')} loading={save.isPending} onPress={submit} />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 16 }}>
        <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{t('keepAccountSecure')}</Text>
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
    confirm({
      title: t('confirmAccountClosure'),
      message: t('accountClosureNotice'),
      confirmText: t('confirmAccountClosure'),
      cancelText: t('cancel'),
      destructive: true,
      onConfirm: () => remove.mutate(),
    });

  return (
    <Screen
      title={t('deleteAccount')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton variant="destructive" icon={Trash} text={t('deleteAccount')} loading={remove.isPending} onPress={ask} />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 16, alignItems: 'center', paddingTop: 24 }}>
        <IconTile icon={Warning} color={colors.error} size={64} />
        <Text variant="headline" style={{ textAlign: 'center' }}>
          {t('deleteAccountConfirm')}
        </Text>
        <Text style={{ color: colors.textSecondary, textAlign: 'center', fontSize: 15, lineHeight: 22 }}>{t('deleteAccountReviewNotice')}</Text>
      </View>
    </Screen>
  );
}

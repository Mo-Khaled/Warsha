/**
 * Port of workshop_settings_screen.dart: the owner's counterpart of the
 * customer settings (no "My Jobs"; owners have a Jobs tab), plus the Go Pro
 * banner and subscription link.
 */
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import Constants from 'expo-constants';
import { Card, ListRow, Screen, SectionHeader, Text } from '@/components/ui';
import { displayName, localizeDigits } from '@/lib/locale';
import { openAppSettings } from '@/lib/location';
import { useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { PreferencesCard } from '@/features/customer/components/PreferencesCard';
import { confirmSignOut } from '@/features/customer/screens/ProfileScreens';
import { GoProBanner } from '@/features/subscription/SubscriptionScreens';

export function WorkshopSettingsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const user = useAuthStore((s) => s.user);

  return (
    <Screen showBack={false} title={t('settings')} scroll padding={16}>
      <View style={{ gap: 12 }}>
        <GoProBanner />

        <SectionHeader label={t('settingsAccount')} />
        <Card>
          <Text weight={700}>{user ? displayName(user.fullName, user.nameAr) : t('account')}</Text>
          {user?.email ? <Text style={{ color: colors.textMuted, fontSize: 12 }}>{user.email}</Text> : null}
        </Card>
        <Card>
          <ListRow icon="edit" title={t('editProfile')} onPress={() => router.push('/account/edit-profile')} />
          <ListRow icon="lock-outline" title={t('changePassword')} onPress={() => router.push('/account/change-password')} />
          <ListRow icon="delete-forever" title={t('deleteAccount')} danger onPress={() => router.push('/account/delete-account')} />
        </Card>

        <SectionHeader label={t('settingsServices')} />
        <Card>
          <ListRow icon="workspace-premium" title={t('mySubscription')} onPress={() => router.push('/subscription/my')} />
        </Card>

        <SectionHeader label={t('settingsPreferences')} />
        <Card>
          <ListRow icon="notifications-none" title={t('notifications')} subtitle={t('manageInSystemSettings')} onPress={openAppSettings} />
        </Card>
        <PreferencesCard />

        <SectionHeader label={t('settingsSupport')} />
        <Card>
          <ListRow icon="support-agent" title={t('contactUs')} onPress={() => router.push('/support/contact')} />
          <ListRow icon="confirmation-number" title={t('myTickets')} onPress={() => router.push('/support/tickets')} />
        </Card>

        <SectionHeader label={t('settingsLegal')} />
        <Card>
          <ListRow icon="description" title={t('termsAndConditions')} onPress={() => router.push('/legal/terms')} />
          <ListRow icon="privacy-tip" title={t('privacyPolicy')} onPress={() => router.push('/legal/privacy')} />
        </Card>

        <Card>
          <ListRow icon="logout" title={t('signOut')} danger onPress={() => confirmSignOut(t)} />
        </Card>
        <Text style={{ color: colors.textTertiary, textAlign: 'center', fontSize: 12 }}>
          {t('appVersionLabel')} {localizeDigits(Constants.expoConfig?.version ?? '')}
        </Text>
      </View>
    </Screen>
  );
}

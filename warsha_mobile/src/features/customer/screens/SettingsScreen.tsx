/**
 * Port of settings_screen.dart: account links, language, theme, support,
 * legal, version, sign out, plus the Go Pro banner and subscription link.
 */
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import Constants from 'expo-constants';
import { Card, ListRow, Screen, SectionHeader, Text } from '@/components/ui';
import { localizeDigits } from '@/lib/locale';
import { useTheme } from '@/theme/ThemeProvider';
import { GoProBanner } from '@/features/subscription/SubscriptionScreens';
import { PreferencesCard } from '../components/PreferencesCard';
import { confirmSignOut } from './ProfileScreens';

export function SettingsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Screen title={t('settings')} scroll padding={16}>
      <View style={{ gap: 12 }}>
        <GoProBanner />
        <SectionHeader label={t('settingsAccount')} />
        <Card>
          <ListRow icon="person-outline" title={t('profile')} onPress={() => router.push('/customer/profile')} />
          <ListRow icon="build" title={t('myJobs')} onPress={() => router.push('/customer/jobs')} />
          <ListRow icon="notifications-none" title={t('notifications')} onPress={() => router.push('/customer/notifications')} />
        </Card>

        <SectionHeader label={t('settingsServices')} />
        <Card>
          <ListRow icon="workspace-premium" title={t('mySubscription')} onPress={() => router.push('/subscription/my')} />
        </Card>

        <SectionHeader label={t('settingsPreferences')} />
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

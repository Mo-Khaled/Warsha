/**
 * Owner settings, styled like the customer's: large title, the account card,
 * then grouped lists — preferences (language and appearance open a sheet,
 * notifications go to the system settings), account, subscription, support
 * and legal — and sign out in red. Same entries as the port of
 * workshop_settings_screen.dart (no "My Jobs": owners have a Jobs tab).
 */
import { useState } from 'react';
import { ScrollView, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import Constants from 'expo-constants';
import { useGetSubscriptionMy } from '@warsha/api';
import { Badge, Card, LargeTitleHeader, ListGroup, ListRow, SectionHeader, TAB_BAR_SPACE, Text, UserAvatar } from '@/components/ui';
import { Bell, CircleHalf, Crown, FileText, Lifebuoy, Lock, PencilSimple, ShieldCheck, Ticket, Translate, Trash } from '@/components/ui/icons';
import { setLanguage } from '@/lib/language';
import { displayName, localizeDigits } from '@/lib/locale';
import { openAppSettings } from '@/lib/location';
import { useAuthStore } from '@/stores/auth';
import { useTheme, type ThemeMode } from '@/theme/ThemeProvider';
import { confirmSignOut } from '@/features/customer/screens/ProfileScreens';
import { OptionSheet } from '@/features/customer/screens/SettingsScreen';
import { hasActiveSubscription } from '@/features/subscription/logic';

type Picker = 'language' | 'theme' | null;

export function WorkshopSettingsScreen() {
  const { t, i18n } = useTranslation();
  const { colors, mode, setMode } = useTheme();
  const insets = useSafeAreaInsets();
  const user = useAuthStore((s) => s.user);
  const subscription = useGetSubscriptionMy();
  const subscribed = subscription.isSuccess && hasActiveSubscription(subscription.data);
  const [picker, setPicker] = useState<Picker>(null);
  const version = Constants.expoConfig?.version;
  const name = user ? displayName(user.fullName, user.nameAr) || user.fullName : '';

  const languages: [string, string][] = [
    ['ar', t('arabic')],
    ['en', t('english')],
  ];
  const themes: [ThemeMode, string][] = [
    ['system', t('systemTheme')],
    ['light', t('lightTheme')],
    ['dark', t('darkTheme')],
  ];

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      <LargeTitleHeader title={t('settings')} />
      <ScrollView contentContainerStyle={{ paddingHorizontal: 20, paddingBottom: TAB_BAR_SPACE + insets.bottom, gap: 8 }}>
        {user ? (
          <Card>
            <View className="flex-row items-center" style={{ gap: 14 }}>
              <UserAvatar photoUrl={user.photoUrl} name={name} size={56} />
              <View style={{ flex: 1 }}>
                <Text variant="headline" weight={700} numberOfLines={1}>
                  {name || t('account')}
                </Text>
                {user.email ? (
                  <Text style={{ color: colors.textSecondary, fontSize: 14 }} numberOfLines={1}>
                    {`⁦${user.email}⁩`}
                  </Text>
                ) : null}
              </View>
            </View>
          </Card>
        ) : null}

        <SectionHeader label={t('settingsPreferences')} />
        <ListGroup>
          <ListRow icon={Translate} title={t('language')} value={i18n.language === 'ar' ? t('arabic') : t('english')} onPress={() => setPicker('language')} />
          <ListRow icon={CircleHalf} title={t('theme')} value={themes.find(([m]) => m === mode)?.[1]} onPress={() => setPicker('theme')} />
          <ListRow icon={Bell} title={t('notifications')} subtitle={t('manageInSystemSettings')} onPress={openAppSettings} />
        </ListGroup>

        <SectionHeader label={t('settingsAccount')} />
        <ListGroup>
          <ListRow icon={PencilSimple} title={t('editProfile')} onPress={() => router.push('/account/edit-profile')} />
          <ListRow icon={Lock} title={t('changePassword')} onPress={() => router.push('/account/change-password')} />
          {subscribed ? (
            <ListRow
              icon={Crown}
              iconColor={colors.warning}
              title={t('mySubscription')}
              onPress={() => router.push('/subscription/my')}
              right={<Badge label={t('active')} tone="filled" size="small" />}
            />
          ) : (
            <ListRow icon={Crown} iconColor={colors.warning} title={t('goPro')} subtitle={t('goProSubtitle')} onPress={() => router.push('/subscription/plans')} />
          )}
          <ListRow icon={Trash} title={t('deleteAccount')} danger onPress={() => router.push('/account/delete-account')} />
        </ListGroup>

        <SectionHeader label={t('settingsSupport')} />
        <ListGroup>
          <ListRow icon={Lifebuoy} title={t('contactUs')} onPress={() => router.push('/support/contact')} />
          <ListRow icon={Ticket} title={t('myTickets')} onPress={() => router.push('/support/tickets')} />
          <ListRow icon={FileText} title={t('termsAndConditions')} onPress={() => router.push('/legal/terms')} />
          <ListRow icon={ShieldCheck} title={t('privacyPolicy')} onPress={() => router.push('/legal/privacy')} />
        </ListGroup>

        <View style={{ marginTop: 16 }}>
          <Card onPress={() => confirmSignOut(t)} accessibilityLabel={t('signOut')}>
            <Text weight={600} style={{ color: colors.error, textAlign: 'center', fontSize: 17 }}>
              {t('signOut')}
            </Text>
          </Card>
        </View>
        {version ? (
          <Text style={{ color: colors.textTertiary, textAlign: 'center', fontSize: 13, marginTop: 8 }}>
            {t('versionLabel', { version: `⁦${localizeDigits(version)}⁩` })}
          </Text>
        ) : null}
      </ScrollView>

      <OptionSheet
        visible={picker === 'language'}
        title={t('language')}
        options={languages}
        value={i18n.language}
        onClose={() => setPicker(null)}
        onPick={(lang) => void setLanguage(lang as 'ar' | 'en')}
      />
      <OptionSheet
        visible={picker === 'theme'}
        title={t('theme')}
        options={themes}
        value={mode}
        onClose={() => setPicker(null)}
        onPick={(m) => setMode(m as ThemeMode)}
      />
    </View>
  );
}

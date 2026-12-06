/**
 * Settings: large title, a profile card (avatar, name, email), then grouped
 * lists — account, preferences (language and appearance open a sheet),
 * subscription, support, legal — and sign out in red. Port of
 * settings_screen.dart.
 */
import { useState } from 'react';
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import Constants from 'expo-constants';
import { useGetSubscriptionMy } from '@warsha/api';
import { Badge, BottomSheet, Card, Icon, ListGroup, ListRow, PressScale, Screen, SectionHeader, Text, UserAvatar } from '@/components/ui';
import { Bell, CaretRight, Check, CircleHalf, Crown, FileText, Lifebuoy, ShieldCheck, Ticket, Translate, Wrench } from '@/components/ui/icons';
import { setLanguage } from '@/lib/language';
import { displayName, localizeDigits } from '@/lib/locale';
import { useAuthStore } from '@/stores/auth';
import { useTheme, type ThemeMode } from '@/theme/ThemeProvider';
import { hasActiveSubscription } from '@/features/subscription/logic';
import { confirmSignOut } from './ProfileScreens';

type Picker = 'language' | 'theme' | null;

export function SettingsScreen() {
  const { t, i18n } = useTranslation();
  const { colors, mode, setMode } = useTheme();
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
    <Screen scroll padding={20}>
      <View style={{ gap: 8 }}>
        <Text accessibilityRole="header" variant="largeTitle" style={{ marginBottom: 8 }}>
          {t('settings')}
        </Text>

        {user ? (
          <Card onPress={() => router.push('/customer/profile')} accessibilityLabel={t('profile')}>
            <View className="flex-row items-center" style={{ gap: 14 }}>
              <UserAvatar photoUrl={user.photoUrl} name={name} size={56} />
              <View style={{ flex: 1 }}>
                <Text variant="headline" weight={700} numberOfLines={1}>
                  {name}
                </Text>
                <Text style={{ color: colors.textSecondary, fontSize: 14 }} numberOfLines={1}>
                  {/* LTR isolate keeps the address in order inside Arabic text. */}
                  {`⁦${user.email}⁩`}
                </Text>
              </View>
              <Icon icon={CaretRight} size={18} color={colors.textTertiary} directional />
            </View>
          </Card>
        ) : null}

        <SectionHeader label={t('settingsPreferences')} />
        <ListGroup>
          <ListRow icon={Translate} title={t('language')} value={i18n.language === 'ar' ? t('arabic') : t('english')} onPress={() => setPicker('language')} />
          <ListRow icon={CircleHalf} title={t('theme')} value={themes.find(([m]) => m === mode)?.[1]} onPress={() => setPicker('theme')} />
          <ListRow icon={Bell} title={t('notifications')} onPress={() => router.push('/customer/notifications')} />
        </ListGroup>

        <SectionHeader label={t('settingsAccount')} />
        <ListGroup>
          <ListRow icon={Wrench} title={t('myJobs')} onPress={() => router.push('/customer/jobs')} />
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
      </View>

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
    </Screen>
  );
}

/** A sheet of mutually exclusive choices with a check on the current one. */
export function OptionSheet({
  visible,
  title,
  options,
  value,
  onClose,
  onPick,
}: {
  visible: boolean;
  title: string;
  options: [string, string][];
  value: string;
  onClose: () => void;
  onPick: (value: string) => void;
}) {
  const { colors } = useTheme();
  return (
    <BottomSheet visible={visible} onClose={onClose} title={title}>
      <View style={{ paddingBottom: 8 }}>
        {options.map(([key, label]) => {
          const selected = key === value;
          return (
            <PressScale
              key={key}
              haptic={false}
              accessibilityRole="radio"
              accessibilityState={{ selected }}
              onPress={() => {
                onClose();
                if (!selected) onPick(key);
              }}
            >
              <View className="flex-row items-center" style={{ minHeight: 56, gap: 12 }}>
                <Text weight={selected ? 600 : 400} style={{ flex: 1, fontSize: 17 }}>
                  {label}
                </Text>
                {selected ? <Icon icon={Check} size={20} color={colors.accent} weight="bold" /> : null}
              </View>
            </PressScale>
          );
        })}
      </View>
    </BottomSheet>
  );
}

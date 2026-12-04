/**
 * Temporary landing screen per role until phases 2-4 port the real
 * dashboards. Lets testers confirm sign-in, role routing, language, theme
 * and sign-out end to end.
 */
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { AppButton, GlassCard, PressScale, Screen, Text } from '@/components/ui';
import { setLanguage } from '@/lib/language';
import { displayName } from '@/lib/locale';
import { useAuthStore, UserRole } from '@/stores/auth';
import { useTheme, type ThemeMode } from '@/theme/ThemeProvider';

export function PhaseHomePlaceholder() {
  const { t, i18n } = useTranslation();
  const { colors, mode, setMode } = useTheme();
  const user = useAuthStore((s) => s.user);
  const logout = useAuthStore((s) => s.logout);
  const signOut = useMutation({ mutationFn: logout });

  const roleLabel =
    user?.role === UserRole.Admin ? t('admin') : user?.role === UserRole.WorkshopOwner ? t('workshopOwner') : t('customer');

  return (
    <Screen showBack={false} title={t('home')} scroll padding={20}>
      <GlassCard>
        <Text variant="titleLarge">{displayName(user?.fullName, user?.nameAr)}</Text>
        <Text style={{ color: colors.textMuted, marginTop: 4 }}>
          {roleLabel} · {user?.email}
        </Text>
        <Text style={{ color: colors.textSecondary, marginTop: 16, lineHeight: 22 }}>{t('phaseComingSoon')}</Text>
      </GlassCard>

      <View style={{ marginTop: 16, gap: 12 }}>
        <Segmented
          options={[
            ['ar', t('arabic')],
            ['en', t('english')],
          ]}
          value={i18n.language}
          onChange={(lang) => void setLanguage(lang as 'ar' | 'en')}
        />
        <Segmented
          options={[
            ['light', t('lightTheme')],
            ['dark', t('darkTheme')],
            ['system', t('system')],
          ]}
          value={mode}
          onChange={(m) => setMode(m as ThemeMode)}
        />
        <View className="flex-row" style={{ gap: 12 }}>
          <View className="flex-1">
            <AppButton outlined text={t('termsAndConditions')} onPress={() => router.push('/legal/terms')} />
          </View>
          <View className="flex-1">
            <AppButton outlined text={t('privacyPolicy')} onPress={() => router.push('/legal/privacy')} />
          </View>
        </View>
        <AppButton text={t('logout')} icon="logout" backgroundColor={colors.error} loading={signOut.isPending} onPress={() => signOut.mutate()} />
      </View>
    </Screen>
  );
}

function Segmented({ options, value, onChange }: { options: [string, string][]; value: string; onChange: (v: string) => void }) {
  const { colors } = useTheme();
  return (
    <View className="flex-row" style={{ backgroundColor: colors.card, borderRadius: 12, borderWidth: 1, borderColor: colors.border, padding: 4 }}>
      {options.map(([key, label]) => {
        const active = key === value;
        return (
          <PressScale
            key={key}
            onPress={() => onChange(key)}
            accessibilityRole="radio"
            accessibilityState={{ selected: active }}
            style={{ flex: 1, paddingVertical: 10, borderRadius: 9, alignItems: 'center', backgroundColor: active ? colors.primary : 'transparent' }}
          >
            <Text weight={600} style={{ color: active ? '#FFFFFF' : colors.textSecondary }}>
              {label}
            </Text>
          </PressScale>
        );
      })}
    </View>
  );
}

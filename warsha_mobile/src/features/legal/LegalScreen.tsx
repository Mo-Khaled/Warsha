/** Port of terms_screen.dart / privacy_screen.dart: sections in the app language. */
import { View } from 'react-native';
import { useTranslation } from 'react-i18next';
import { GlassCard, Screen, Text } from '@/components/ui';
import { localizeDigits } from '@/lib/locale';
import { useTheme } from '@/theme/ThemeProvider';
import { privacy, terms, type LegalDoc } from './content';

export function LegalScreen({ doc }: { doc: 'terms' | 'privacy' }) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const content: LegalDoc = doc === 'terms' ? terms : privacy;
  const sections = i18n.language === 'ar' ? content.ar : content.en;

  return (
    <Screen title={doc === 'terms' ? t('termsAndConditions') : t('privacyPolicy')} scroll padding={20}>
      <Text style={{ color: colors.textTertiary, fontSize: 12, marginBottom: 16 }}>
        {t('lastUpdated')}: {localizeDigits(content.lastUpdated)}
      </Text>
      <View style={{ gap: 12 }}>
        {sections.map((s) => (
          <GlassCard key={s.title} blur={false}>
            <Text variant="titleMedium">{s.title}</Text>
            <Text style={{ color: colors.textSecondary, marginTop: 8, lineHeight: 22 }}>{s.body}</Text>
          </GlassCard>
        ))}
      </View>
    </Screen>
  );
}

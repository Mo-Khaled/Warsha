import { useTranslation } from 'react-i18next';
import { Card, Segmented, Text } from '@/components/ui';
import { setLanguage } from '@/lib/language';
import { useTheme, type ThemeMode } from '@/theme/ThemeProvider';

/** Language and theme pickers (also used on the profile screen). */
export function PreferencesCard() {
  const { t, i18n } = useTranslation();
  const { mode, setMode } = useTheme();
  return (
    <Card>
      <Text weight={600} style={{ marginBottom: 8 }}>
        {t('language')}
      </Text>
      <Segmented
        options={[
          ['ar', t('arabic')],
          ['en', t('english')],
        ]}
        value={i18n.language}
        onChange={(lang) => void setLanguage(lang as 'ar' | 'en')}
      />
      <Text weight={600} style={{ marginTop: 16, marginBottom: 8 }}>
        {t('theme')}
      </Text>
      <Segmented
        options={[
          ['light', t('lightTheme')],
          ['dark', t('darkTheme')],
          ['system', t('systemTheme')],
        ]}
        value={mode}
        onChange={(m) => setMode(m as ThemeMode)}
      />
    </Card>
  );
}

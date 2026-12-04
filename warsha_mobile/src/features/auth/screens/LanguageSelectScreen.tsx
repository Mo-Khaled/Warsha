/** Port of language_selection_screen.dart. */
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { LinearGradient } from 'expo-linear-gradient';
import { MaterialIcons } from '@expo/vector-icons';
import { GradientBackground, PressScale, Text } from '@/components/ui';
import { setLanguage } from '@/lib/language';
import { useTheme } from '@/theme/ThemeProvider';
import type { Language } from '@/i18n';

export function LanguageSelectScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();

  const choose = async (lang: Language) => {
    // May restart the app to switch direction; the start-up route then
    // continues to onboarding because the language is now marked as chosen.
    await setLanguage(lang);
    router.replace('/onboarding');
  };

  return (
    <View style={{ flex: 1 }}>
      <GradientBackground />
      <View className="flex-1 justify-center p-6">
        <View className="items-center">
          <LinearGradient
            colors={[colors.glowBlue, '#1E40AF']}
            start={{ x: 0, y: 0 }}
            end={{ x: 1, y: 1 }}
            style={{ width: 84, height: 84, borderRadius: 26, alignItems: 'center', justifyContent: 'center' }}
          >
            <MaterialIcons name="build" size={40} color="#FFFFFF" />
          </LinearGradient>
        </View>
        <Text weight={800} style={{ fontSize: 26, textAlign: 'center', marginTop: 28 }}>
          {t('selectLanguage')}
        </Text>
        <Text style={{ color: colors.textTertiary, textAlign: 'center', marginTop: 8 }}>{t('chooseYourLanguage')}</Text>
        <View style={{ marginTop: 40, gap: 14 }}>
          <LanguageCard flag="🇪🇬" title={t('arabic')} rtl onPress={() => choose('ar')} />
          <LanguageCard flag="🇬🇧" title={t('english')} onPress={() => choose('en')} />
        </View>
      </View>
    </View>
  );
}

function LanguageCard({ flag, title, rtl = false, onPress }: { flag: string; title: string; rtl?: boolean; onPress: () => void }) {
  const { colors } = useTheme();
  return (
    <PressScale onPress={onPress} scaleTo={0.97} accessibilityLabel={title}>
      <View
        style={{
          padding: 18,
          borderRadius: 18,
          borderWidth: 1,
          borderColor: colors.border,
          backgroundColor: colors.card,
          flexDirection: 'row',
          alignItems: 'center',
          direction: rtl ? 'rtl' : 'ltr',
        }}
      >
        <Text style={{ fontSize: 28 }}>{flag}</Text>
        <Text weight={700} style={{ fontSize: 16, flex: 1, marginHorizontal: 16, fontFamily: rtl ? 'Cairo_700Bold' : 'Inter_700Bold' }}>
          {title}
        </Text>
        <MaterialIcons name={rtl ? 'chevron-left' : 'chevron-right'} size={22} color={colors.textDisabled} />
      </View>
    </PressScale>
  );
}

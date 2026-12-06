/**
 * First-run language choice. Pick a card (bold border + check, never colour
 * alone), then Continue. The title is shown in both languages so either
 * reader can find their way before choosing.
 */
import { useState } from 'react';
import { ScrollView, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { AppButton, BottomActionBar, Icon, PressScale, Text, WarshaMark } from '@/components/ui';
import { Check } from '@/components/ui/icons';
import { setLanguage } from '@/lib/language';
import { useTheme } from '@/theme/ThemeProvider';
import { raised } from '@/theme/elevation';
import type { Language } from '@/i18n';

export function LanguageSelectScreen() {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  const current: Language = i18n.language === 'en' ? 'en' : 'ar';
  const [selected, setSelected] = useState<Language>(current);
  const [busy, setBusy] = useState(false);
  const other: Language = current === 'ar' ? 'en' : 'ar';

  const confirm = async () => {
    setBusy(true);
    // May restart the app to switch direction; the start-up route then
    // continues to onboarding because the language is now marked as chosen.
    await setLanguage(selected);
    router.replace('/onboarding');
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScrollView contentContainerStyle={{ paddingHorizontal: 20, paddingTop: insets.top + 56, paddingBottom: 140 }}>
        <View style={{ alignItems: 'flex-start' }}>
          <WarshaMark size={168} />
        </View>
        <Text accessibilityRole="header" variant="title" style={{ fontSize: 32, lineHeight: 42, marginTop: 28 }}>
          {t('selectLanguage')}
        </Text>
        <Text variant="body" style={{ color: colors.textSecondary, marginTop: 4, writingDirection: other === 'ar' ? 'rtl' : 'ltr' }}>
          {t('selectLanguage', { lng: other })}
        </Text>
        <View accessibilityRole="radiogroup" style={{ marginTop: 28, gap: 12 }}>
          <LanguageCard lang="ar" badge="ع" title={t('arabic')} selected={selected === 'ar'} onPress={() => setSelected('ar')} />
          <LanguageCard lang="en" badge="En" title={t('english')} selected={selected === 'en'} onPress={() => setSelected('en')} />
        </View>
      </ScrollView>
      <View style={{ position: 'absolute', left: 0, right: 0, bottom: 0 }}>
        <BottomActionBar>
          <AppButton text={t('continueLabel')} loading={busy} onPress={() => void confirm()} />
        </BottomActionBar>
      </View>
    </View>
  );
}

/** Each card is laid out in its own language's direction. */
function LanguageCard({ lang, badge, title, selected, onPress }: { lang: Language; badge: string; title: string; selected: boolean; onPress: () => void }) {
  const { colors, scheme } = useTheme();
  return (
    <PressScale profile="card" onPress={onPress} accessibilityRole="radio" accessibilityState={{ checked: selected }} accessibilityLabel={title}>
      <View
        style={[
          { direction: lang === 'ar' ? 'rtl' : 'ltr', flexDirection: 'row', alignItems: 'center', gap: 14, minHeight: 76, paddingHorizontal: 16, borderRadius: 22, backgroundColor: colors.card },
          raised(scheme),
          { borderWidth: 2, borderColor: selected ? colors.textPrimary : 'transparent' },
        ]}
      >
        <View style={{ width: 44, height: 44, borderRadius: 22, backgroundColor: colors.cardHighlight, alignItems: 'center', justifyContent: 'center' }}>
          <Text weight={600} style={{ fontSize: 16 }}>
            {badge}
          </Text>
        </View>
        <Text weight={600} style={{ flex: 1, fontSize: 18, writingDirection: lang === 'ar' ? 'rtl' : 'ltr' }}>
          {title}
        </Text>
        {selected ? (
          <View style={{ width: 26, height: 26, borderRadius: 13, backgroundColor: colors.primary, alignItems: 'center', justifyContent: 'center' }}>
            <Icon icon={Check} size={15} color={colors.onPrimary} weight="bold" />
          </View>
        ) : (
          <View style={{ width: 26, height: 26, borderRadius: 13, borderWidth: 2, borderColor: colors.textTertiary }} />
        )}
      </View>
    </PressScale>
  );
}

/** Port of onboarding_screen.dart: three swipeable intro pages. */
import { useRef, useState } from 'react';
import { FlatList, useWindowDimensions, View, type ListViewToken } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { MaterialIcons } from '@expo/vector-icons';
import { BlurView } from 'expo-blur';
import { EntranceFadeSlide, GradientBackground, PressScale, Text } from '@/components/ui';
import { haptics } from '@/lib/haptics';
import { prefs, PrefKey } from '@/lib/storage';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

type Page = { icon: keyof typeof MaterialIcons.glyphMap; title: string; description: string; color: string };

export function OnboardingScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const { width } = useWindowDimensions();
  const insets = useSafeAreaInsets();
  const listRef = useRef<FlatList<Page>>(null);
  const [current, setCurrent] = useState(0);

  const pages: Page[] = [
    { icon: 'search', title: t('onboardingTitle1'), description: t('onboardingDesc1'), color: colors.glowBlue },
    { icon: 'calendar-month', title: t('onboardingTitle2'), description: t('onboardingDesc2'), color: '#059669' },
    { icon: 'track-changes', title: t('onboardingTitle3'), description: t('onboardingDesc3'), color: colors.purple },
  ];
  const isLast = current === pages.length - 1;

  // FlatList requires a stable onViewableItemsChanged; setCurrent is stable.
  const [onViewable] = useState(() => ({ viewableItems }: { viewableItems: ListViewToken[] }) => {
    const first = viewableItems[0];
    if (first?.index != null) setCurrent(first.index);
  });

  const next = () => {
    haptics.light();
    listRef.current?.scrollToIndex({ index: current + 1, animated: true });
  };

  const finish = () => {
    haptics.light();
    prefs.setBool(PrefKey.onboardingCompleted, true);
    router.replace('/login');
  };

  return (
    <View style={{ flex: 1 }}>
      <GradientBackground />
      <View style={{ flex: 1, paddingTop: insets.top }}>
        <FlatList
          ref={listRef}
          data={pages}
          horizontal
          pagingEnabled
          showsHorizontalScrollIndicator={false}
          keyExtractor={(_, i) => String(i)}
          onViewableItemsChanged={onViewable}
          viewabilityConfig={{ itemVisiblePercentThreshold: 60 }}
          renderItem={({ item, index }) => (
            <View style={{ width }} className="flex-1 items-center justify-center px-10">
              <OnboardingPage key={`${index}-${index === current}`} page={item} />
            </View>
          )}
        />
        <View style={{ paddingHorizontal: 24, paddingBottom: insets.bottom + 36 }}>
          <View className="flex-row justify-center" style={{ gap: 8 }}>
            {pages.map((_, i) => (
              <View
                key={i}
                style={{
                  width: i === current ? 28 : 8,
                  height: 8,
                  borderRadius: 4,
                  backgroundColor: i === current ? colors.glowBlue : colors.border,
                }}
              />
            ))}
          </View>
          <PressScale onPress={isLast ? finish : next} scaleTo={0.97} haptic={false} style={{ marginTop: 28 }}>
            <View
              style={{
                height: 52,
                borderRadius: 16,
                backgroundColor: colors.glowBlue,
                alignItems: 'center',
                justifyContent: 'center',
                shadowColor: colors.glowBlue,
                shadowOpacity: 0.35,
                shadowRadius: 20,
                shadowOffset: { width: 0, height: 8 },
              }}
            >
              <Text weight={700} style={{ fontSize: 16, color: '#FFFFFF' }}>
                {isLast ? t('getStarted') : t('next')}
              </Text>
            </View>
          </PressScale>
          {!isLast ? (
            <PressScale onPress={finish} haptic={false} style={{ alignSelf: 'center', padding: 12 }}>
              <Text weight={700} style={{ fontSize: 15 }}>
                {t('skip')}
              </Text>
            </PressScale>
          ) : (
            <View style={{ height: 48 }} />
          )}
        </View>
      </View>
    </View>
  );
}

function OnboardingPage({ page }: { page: Page }) {
  const { colors, scheme } = useTheme();
  return (
    <View className="items-center">
      <EntranceFadeSlide>
        <View
          style={{
            width: 112,
            height: 112,
            borderRadius: 56,
            overflow: 'hidden',
            borderWidth: 1,
            borderColor: withAlpha(page.color, 0.35),
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <BlurView intensity={30} tint={scheme} style={{ position: 'absolute', inset: 0 }} />
          <View style={{ position: 'absolute', inset: 0, backgroundColor: withAlpha(page.color, 0.16) }} />
          <MaterialIcons name={page.icon} size={52} color={page.color} />
        </View>
      </EntranceFadeSlide>
      <EntranceFadeSlide delay={100}>
        <Text weight={800} style={{ fontSize: 26, lineHeight: 31, textAlign: 'center', marginTop: 40 }}>
          {page.title}
        </Text>
      </EntranceFadeSlide>
      <EntranceFadeSlide delay={180}>
        <Text style={{ fontSize: 15, lineHeight: 24, color: colors.textMuted, textAlign: 'center', marginTop: 16 }}>
          {page.description}
        </Text>
      </EntranceFadeSlide>
    </View>
  );
}

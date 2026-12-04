/**
 * Animated brand splash (port of SplashScreen's visuals). Shown for at least
 * one second after the native splash hides, as in the Flutter app.
 */
import { useEffect } from 'react';
import { View } from 'react-native';
import { useTranslation } from 'react-i18next';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withSpring, withTiming } from 'react-native-reanimated';
import { GradientBackground, Text, WarshaLogo } from '@/components/ui';
import { useTheme } from '@/theme/ThemeProvider';

export function SplashView() {
  const { colors } = useTheme();
  const { t } = useTranslation();
  const intro = useSharedValue(0);
  const scale = useSharedValue(0.8);

  useEffect(() => {
    intro.value = withTiming(1, { duration: 540, easing: Easing.out(Easing.quad) });
    scale.value = withSpring(1, { damping: 6, stiffness: 120 });
  }, [intro, scale]);

  const introStyle = useAnimatedStyle(() => ({
    opacity: intro.value,
    transform: [{ translateY: (1 - intro.value) * 18 }],
  }));
  const logoStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  return (
    <View style={{ flex: 1 }}>
      <GradientBackground />
      <View className="flex-1 items-center justify-center px-6" style={{ paddingBottom: 80 }}>
        <Animated.View style={[{ alignItems: 'center' }, introStyle]}>
          <Animated.View
            style={[
              {
                padding: 8,
                borderRadius: 999,
                shadowColor: colors.glowBlue,
                shadowOpacity: 0.45,
                shadowRadius: 40,
                shadowOffset: { width: 0, height: 0 },
              },
              logoStyle,
            ]}
          >
            <WarshaLogo size={112} />
          </Animated.View>
          {/* Brand wordmarks are fixed, not translated (Flutter shows both). */}
          <Text weight={800} style={{ fontSize: 32, letterSpacing: -1, marginTop: 28, fontFamily: 'Inter_800ExtraBold' }}>
            Warsha
          </Text>
          <Text weight={500} style={{ fontSize: 18, color: colors.textMuted, marginTop: 6, fontFamily: 'Cairo_500Medium' }}>
            ورشة
          </Text>
          <Text style={{ color: colors.textMuted, marginTop: 20, textAlign: 'center' }}>{t('splashTagline')}</Text>
        </Animated.View>
      </View>
    </View>
  );
}
